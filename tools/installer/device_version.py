"""Read the camera model and firmware through the Windows WPD DEVICE object."""
import ctypes as C
import re


DEVICE_PROPERTIES = "26d4979a-e643-4626-9e2b-736dc0c92fdc"
PORTABLE_DEVICE = ("728a21c5-3d9e-48d7-9810-864848f0f404", "625e2df8-6392-4cf0-9ad1-3cfa5f17775c")
KEY_COLLECTION = ("de2d022d-2480-43be-97f0-d1fa2cf98f4f", "dada2357-e0ad-492e-98db-dd61c53ba353")
GENERIC_READ = 0x80000000
SUPPORTED = "1.3.2"


def _identify(device, model, firmware):
    if not isinstance(model, str) or not model.strip():
        raise ValueError("相机未返回有效的机型，请重新连接 USB。")
    model = " ".join(model.split())
    if model.casefold() not in ("canon eos r5m2", "canon eos r5 mark ii", "eos r5m2", "eos r5 mark ii"):
        raise ValueError("机型不匹配，请连接 Canon EOS R5 Mark II。")
    # This model reports e.g. "3-1.3.2" on the Windows MTP driver.
    match = re.fullmatch(r"(?:3-)?([0-9]+\.[0-9]+\.[0-9]+)", firmware.strip()) if isinstance(firmware, str) else None
    if not match:
        raise ValueError("无法识别相机返回的固件版本，请重新连接 USB。")
    version = match.group(1)
    return dict(device=device, model="Canon EOS R5 Mark II", version=version,
                compatible=version == SUPPORTED)


def _read_properties(wpd, device):
    model = wpd.KEY(DEVICE_PROPERTIES, 8)
    firmware = wpd.KEY(DEVICE_PROPERTIES, 3)
    # IPortableDevice::Content -> IPortableDeviceContent::Properties ->
    # IPortableDeviceProperties::GetValues. Select only the two required keys.
    with wpd.create(*KEY_COLLECTION) as keys:
        for key in (model, firmware):
            keys.call(5, [C.POINTER(wpd.KEY)], C.byref(key))
        content_ptr = wpd.P()
        device.call(5, [C.POINTER(wpd.P)], C.byref(content_ptr))
        with wpd.COM(content_ptr) as content:
            props_ptr = wpd.P()
            content.call(4, [C.POINTER(wpd.P)], C.byref(props_ptr))
            with wpd.COM(props_ptr) as props:
                result_ptr = wpd.P()
                props.call(5, [C.c_wchar_p, wpd.P, C.POINTER(wpd.P)],
                           "DEVICE", keys.p, C.byref(result_ptr))
                with wpd.Values(result_ptr) as result:
                    return result.get(model), result.get(firmware)


def read_version(expected=None):
    """Return the device ID for internal binding only. Never log or display it."""
    import wpd_probe as wpd
    from wpd_factory import device_ids

    try:
        wpd.ole.CoInitializeEx(None, 0)
        try:
            ids = device_ids()
            if not ids:
                raise RuntimeError("未找到 EOS R5 Mark II。请开机并用 USB 数据线连接电脑。")
            if len(ids) != 1:
                raise RuntimeError("检测到多台相机，请只连接一台 EOS R5 Mark II。")
            device_id = ids[0]
            if expected is not None and device_id != expected:
                raise RuntimeError("连接的相机已更换，请重新读取机身版本。")
            with wpd.create(*PORTABLE_DEVICE) as device, wpd.values() as client:
                client.setstr(wpd.KEY(wpd.CLIENT, 2), "CrazyLantern R52")
                client.set32(wpd.KEY(wpd.CLIENT, 9), GENERIC_READ)
                device.call(3, [C.c_wchar_p, wpd.P], device_id, client.p)
                try:
                    model, firmware = _read_properties(wpd, device)
                finally:
                    device.call(8, [])
        finally:
            wpd.ole.CoUninitialize()
    except OSError as exc:
        raise RuntimeError("无法读取机身信息。请关闭 EOS Utility 等占用相机的软件，检查 USB 连接后重试。") from exc
    return _identify(device_id, model, firmware)
