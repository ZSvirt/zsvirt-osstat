Name:           zsvirt-osstat
Version:        1.0.0
Release:        2.el8
Summary:        System status statistics collector for ZSVirt

%{!?_unitdir:%global _unitdir /usr/lib/systemd/system}

License:        Apache-2.0
Source0:        %{name}-%{version}.tar.gz

BuildArch:      noarch
Requires:       /bin/bash
Requires:       bzip2
Requires:       coreutils
Requires:       findutils
Requires:       procps-ng
Requires:       systemd
Requires:       sysstat
Requires:       tar
Requires:       util-linux
Requires(post): systemd
Requires(preun): systemd
Requires(postun): systemd

%description
zsvirt-osstat periodically collects operating system statistics, rotates the
active statistics files, and retains generated backups for seven days.

%prep
%setup -q

%build
# The package contains shell scripts only; no compilation is required.

%install
rm -rf %{buildroot}

install -D -p -m 0755 src/zsvirt-osstat \
    %{buildroot}%{_bindir}/getosstat
install -D -p -m 0755 src/zsvirt_check_osstat.sh \
    %{buildroot}%{_bindir}/zsvirt_check_osstat.sh
install -D -p -m 0644 conf/getosstat \
    %{buildroot}%{_sysconfdir}/sysconfig/getosstat
install -D -p -m 0644 zsvirt-osstat.service \
    %{buildroot}%{_unitdir}/zsvirt-osstat.service
install -d -m 0700 %{buildroot}%{_localstatedir}/log/zsvirt-getosstat

%check
/bin/bash -n src/zsvirt-osstat
/bin/sh -n src/zsvirt_check_osstat.sh

%post
%{_bindir}/systemctl daemon-reload >/dev/null 2>&1 || :

%preun
if [ "$1" -eq 0 ]; then
    %{_bindir}/systemctl --no-reload disable --now zsvirt-osstat.service \
        >/dev/null 2>&1 || :
fi

%postun
%{_bindir}/systemctl daemon-reload >/dev/null 2>&1 || :
if [ "$1" -ge 1 ]; then
    %{_bindir}/systemctl try-restart zsvirt-osstat.service >/dev/null 2>&1 || :
fi

%files
%license LICENSE
%{_bindir}/getosstat
%{_bindir}/zsvirt_check_osstat.sh
%config(noreplace) %{_sysconfdir}/sysconfig/getosstat
%{_unitdir}/zsvirt-osstat.service
%dir %attr(0700,root,root) %{_localstatedir}/log/zsvirt-getosstat

%changelog
* Tue Sep 29 2026 ZStack Team - 1.0.0-2
- Replace SUSE killproc/checkproc with portable pidfile helpers for EL8.

* Fri Aug 28 2026 ZStack Team - 1.0.0-1
- Initial zsvirt-osstat package.
