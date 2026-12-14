using System.Text.Json.Nodes;
using WaterGateway;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSignalR();
builder.Services.AddSingleton<DafRecorder>();
builder.Services.AddHostedService(sp => sp.GetRequiredService<DafRecorder>());
builder.Services.AddSingleton<PlcGateway>();
builder.Services.AddHostedService(sp => sp.GetRequiredService<PlcGateway>());
builder.Services.AddSingleton<NetworkStore>();
builder.Services.AddCors(o => o.AddDefaultPolicy(p => p
    .WithOrigins("http://localhost:5174")
    .AllowAnyHeader().AllowAnyMethod().AllowCredentials()));

var app = builder.Build();
app.UseCors();
app.UseDefaultFiles();
app.UseStaticFiles();   // serves the built React HMI from wwwroot (optional)

// ---- Operator HMI ---------------------------------------------------------
var plc = app.MapGroup("/api/plc");

plc.MapGet("/status", (PlcGateway gw) => Results.Ok(gw.Snapshot()));
plc.MapGet("/events", (PlcGateway gw) => Results.Ok(gw.Events()));
plc.MapGet("/signals", (PlcGateway gw) => Results.Ok(gw.Signals()));   // DAF polling

plc.MapPost("/command", async (JsonObject cmd, PlcGateway gw, CancellationToken ct) =>
{
    var r = await gw.SendCommandAsync(cmd, CommandSource.Hmi, ct);
    return r.Ok ? Results.Ok(r) : Results.BadRequest(r);
});

// ---- SPECTRAL Safety Gateway sink -----------------------------------------
// Only remoteValve / confirmRemote / rollbackRemote / heartbeat; the PLC checks
// authority, the Mode 5 envelope, the link and the valve limit again.
var spectral = app.MapGroup("/api/spectral").AddEndpointFilter(async (ctx, next) =>
{
    var key = ctx.HttpContext.RequestServices.GetRequiredService<IConfiguration>()["Spectral:ApiKey"];
    if (!string.IsNullOrEmpty(key) && ctx.HttpContext.Request.Headers["X-Spectral-Key"] != key)
        return Results.Unauthorized();
    return await next(ctx);
});

spectral.MapPost("/command", async (JsonObject cmd, PlcGateway gw, CancellationToken ct) =>
{
    var r = await gw.SendCommandAsync(cmd, CommandSource.Spectral, ct);
    return r.Ok ? Results.Ok(r) : Results.BadRequest(r);
});

spectral.MapPost("/heartbeat", async (PlcGateway gw, CancellationToken ct) =>
{
    var ok = await gw.SendHeartbeatAsync(ct);
    return ok ? Results.Ok(new { ok }) : Results.BadRequest(new { ok, reason = "PLC offline" });
});

// ---- DAF Parquet recorder (training data for the SPECTRAL sidecar models) ----
var daf = app.MapGroup("/api/daf");
daf.MapGet("/recorder", (DafRecorder r) => Results.Ok(r.Info()));
daf.MapPost("/recorder/rotate", (DafRecorder r) => { r.Rotate(); return Results.Ok(new { ok = true }); });
// operator control from the HMI: start | pause | resume | stop
daf.MapPost("/recorder/{action}", (string action, DafRecorder r) =>
{
    var (ok, reason) = r.Control(action);
    return ok ? Results.Ok(new { ok = true, recorder = r.Info() }) : Results.BadRequest(new { ok = false, reason });
});

// ---- Network topology (network configuration page) ---------------------------
// The running topology is in the PLC status (network.topology); these keep the history.
var net = app.MapGroup("/api/network");
net.MapGet("/history", async (NetworkStore s, CancellationToken ct) => Results.Ok(await s.HistoryAsync(ct)));
net.MapGet("/history/{version:int}", (int version, NetworkStore s) =>
    s.Get(version) is { } t ? Results.Ok(t) : Results.NotFound());
net.MapPost("/apply", async (JsonObject body, NetworkStore s, CancellationToken ct) =>
{
    if (body["topology"] is not JsonObject t) return Results.BadRequest(new { ok = false, reason = "no topology" });
    var (ok, msg, version) = await s.ApplyAsync(t, body["comment"]?.ToString(), ct);
    return ok ? Results.Ok(new { ok, version }) : Results.BadRequest(new { ok, reason = msg });
});

app.MapHub<PlcHub>("/hubs/plc");

app.Run();
