"""Sanity checks on compiled Lab artifacts, independent of phone tests."""
import sys
from zipfile import ZipFile

with ZipFile(sys.argv[1]) as base, ZipFile(sys.argv[2]) as lab:
    assert lab.testzip() is None
    assert len(lab.namelist()) == len(set(lab.namelist()))
    assert lab.read("META-INF/xposed/scope.list").splitlines() == [b"com.google.android.youtube"]
    for name in ("java_init.list", "module.prop"):
        path = "META-INF/xposed/" + name
        assert lab.read(path) == base.read(path)
    native = {name for name in base.namelist() if name.startswith("lib/")}
    assert len(native) == 11
    assert native == {name for name in lab.namelist() if name.startswith("lib/")}
    for name in native | {"classes4.dex"}:
        assert lab.read(name) == base.read(name), name
    dex = lab.read("classes2.dex")
    assert dex != base.read("classes2.dex")
    for value in ("activation=pass", "activation=suppress", "layout=pass", "layout=suppress",
                  "schedule=empty", "schedule=installed", "schedule=scan", "schedule=pass", "schedule candidates=", "activation field=", "activation=fallback-pass", "trigger count=", "lab_release", "lab2_activation", "lab_activation", "lab_layout", "lab_shorts", "lab_trace", " positionMs=",
                  "YTHALab", "suppress_video_slot", "io.github.devagmi.ythavideolab"):
        assert value.encode() + b"\0" in dex, value
    for key in ("lab_activation", "lab_shorts", "lab_layout", "lab_trace"):
        assert key.encode() in lab.read("resources.arsc"), key
    print("OK: scope, metadata, native libraries, dependency DEX, hook decisions, progress and resources")
