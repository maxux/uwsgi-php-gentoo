# uWSGI PHP Plugin for Gentoo

Theses scripts install a local uWSGI binary on a specific user home directory.
This binary is compiled for running only PHP setup correctly for a Gentoo host PHP install.

Only requirement is an existing venv for python for isolation:
```bash
(username) $ python -m venv ~/.runtime
(root) # bash setup.sh USERNAME
```
