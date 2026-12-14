"""spectral_sdk - DAF Parquet lake access and SPECTRAL sidecar ONNX packaging / validation.

    from spectral_sdk import lake, contract
    spec = contract.load_spec("spectral_model.yaml")
    df   = lake.load_signals("../data/daf", columns=contract.feature_names(spec) + ["label.leak"])
    w    = lake.make_windows(df, contract.feature_names(spec), ...)
    ...
    contract.finalize(onnx_model, spec, training_info, "model.onnx")

    python -m spectral_sdk validate model.onnx --lake ../data/daf
    python -m spectral_sdk lake ../data/daf
"""
from . import contract, lake  # noqa: F401

__all__ = ["contract", "lake"]
