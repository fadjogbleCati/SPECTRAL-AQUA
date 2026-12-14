using System.Text.Json.Nodes;
using WaterGateway;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSignalR();
builder.Services.AddSingleton<DafRecorder>();
builder.Services.AddHostedService(sp => sp.GetRequiredService<DafRecorder>());
builder.Services.AddSingleton<PlcGateway>();
builder.Services.AddHostedService(sp => sp.GetRequiredService<PlcGateway>());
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

app.MapHub<PlcHub>("/hubs/plc");

app.Run();
