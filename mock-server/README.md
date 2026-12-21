# Mock SendGrid API for tests

`make test-docker` runs the test suite against a local mock of `api.sendgrid.com`:

- **prism**: [Prism](https://github.com/stoplightio/prism) v2.0.17 mocking `oai_stoplight.json`.
  The binary's sha256 is checked in `Dockerfile.prism`.
- **nginx**: answers TLS as `api.sendgrid.com` with the self-signed test certificate in
  `nginx/` and proxies to prism. The certificate and key exist only for this mock.
- **helper-runner**: the repo's root `Dockerfile`, which trusts that certificate and runs
  `make test-integ`.

These files used to be downloaded at test time from `sendgrid/sendgrid-oai`, which is no
longer publicly readable. They are copied from sendgrid-java's `mock-server/`
(sendgrid/sendgrid-java#788); `oai_stoplight.json` is the spec from `sendgrid/sendgrid-oai`
commit `eb7a825bf06dfec7da2622735c5334c0d35da9fa`.
