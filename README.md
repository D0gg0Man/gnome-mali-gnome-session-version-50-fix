# gnome-mali-gnome-session-version-50-fix

Makes the GNOME Mali session start under GNOME Shell 50 / mutter 18, while
remaining compatible with GNOME 49.

## Background

The GNOME Mali session runs stock GNOME Shell on a Mali GPU via HWC2, using
a patched libhybris + the drmadapter EGL platform (no GDM, launched from
greetd). It worked on GNOME 49 / mutter 17. The 49->50 upgrade broke it
entirely in the session-launch and seat layers, not the graphics stack.

Four things changed between 49 and 50:

1. Session launch moved to a systemd-target model. GNOME 50 starts the
   shell via Requires=org.gnome.Shell@user.service in the session's
   gnome-session@<session>.target.d/session.conf drop-in. gnome-mali had
   no such drop-in, so gnome-session reached its target but never started
   gnome-shell.
2. The shell unit changed from org.gnome.Shell@wayland to
   org.gnome.Shell@<mode>. The wrapper gates gnome-shell on the gnome-mali
   session via HYBRIS_EGLPLATFORM=drmadapter (the phrog greeter pollutes
   XDG_SESSION_DESKTOP to "phosh").
3. mutter 18 needs XDG_SESSION_ID to find its logind session and acquire
   seat0, else it runs headless with no GPU. The launcher imports
   XDG_SESSION_ID/SEAT/VTNR.
4. mutter 18 needs the EGL_KHR_platform_gbm client extension -- fixed in
   libhybris (see Dependencies), not here.

## Install

    sudo ./install.sh

## Dependencies (outside this repo)

- libhybris built with --enable-glvnd, GLVND vendor advertising
  EGL_KHR_platform_gbm so mutter 18 routes the GBM platform display to
  hybris/drmadapter instead of mesa.
- libdrm-hybris.so + wlegl_server.so shims.
- the drmadapter EGL platform.

## Compatibility

The drop-in and XDG_SESSION_ID import are harmless on GNOME 49, so this
works on both 49 and 50.
