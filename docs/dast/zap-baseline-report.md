# ZAP Scanning Report

ZAP by [Checkmarx](https://checkmarx.com/).


## Summary of Alerts

| Risk Level | Number of Alerts |
| --- | --- |
| High | 1 |
| Medium | 1 |
| Low | 5 |
| Informational | 1 |




## Insights

| Level | Reason | Site | Description | Statistic |
| --- | --- | --- | --- | --- |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of responses with status code 2xx | 28 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of responses with status code 3xx | 14 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of responses with status code 4xx | 57 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of endpoints with content type application/json | 20 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of endpoints with content type text/html | 80 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Percentage of endpoints with method GET | 100 % |
| Info | Informational | http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com | Count of total endpoints | 5    |







## Alerts

| Name | Risk Level | Number of Instances |
| --- | --- | --- |
| nginx Version with Known Vulnerabilities | High | 1 |
| Content Security Policy (CSP) Header Not Set | Medium | 3 |
| Cross-Origin-Resource-Policy Header Missing or Invalid | Low | 1 |
| In Page Banner Information Leak | Low | 3 |
| Permissions Policy Header Not Set | Low | 3 |
| Server Leaks Version Information via "Server" HTTP Response Header Field | Low | 5 |
| X-Content-Type-Options Header Missing | Low | 1 |
| Storable and Cacheable Content | Informational | 5 |




## Alert Detail



### [ nginx Version with Known Vulnerabilities ](https://www.zaproxy.org/docs/alerts/20020/)



##### High (Medium)

### Description

The server disclosed the version of a server side technology it is running via an HTTP response header, and that version is affected by known vulnerabilities. The version, header and vulnerabilities, listed by severity, are given in the other info. See the references for the details of each.
Note that some distributions backport security fixes without changing the version number, so check whether the fixes have actually been applied before reporting these as confirmed.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: `The server disclosed that it is running nginx version 1.31.7 via the "Server" HTTP response header.

10 known vulnerabilities: 0 critical, 3 high, 4 medium, 3 low.

High: CVE-2026-113425, CVE-2026-118899, CVE-2026-123007

Medium: CVE-2026-120967, CVE-2026-121810, CVE-2026-123633, CVE-2026-123634

Low: CVE-2026-120993, CVE-2026-123640, CVE-2026-125283`


Instances: 1

### Solution

Upgrade nginx to a supported version which includes fixes for the listed vulnerabilities. Also configure the server not to disclose its version, e.g. by setting "server_tokens off;".

### Reference


* [ https://nginx.org/en/security_advisories.html ](https://nginx.org/en/security_advisories.html)
* [ https://nginx.org/en/CHANGES ](https://nginx.org/en/CHANGES)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-113425 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-113425)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-118899 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-118899)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123007 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123007)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-120967 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-120967)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-121810 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-121810)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123633 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123633)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123634 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123634)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-120993 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-120993)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123640 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-123640)
* [ https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-125283 ](https://www.zaproxy.org/docs/desktop/addons/passive-scan-rules/nginx-known-vulnerabilities/#cve-2026-125283)


#### CWE Id: [ 1395 ](https://cwe.mitre.org/data/definitions/1395.html)


#### WASC Id: 13

#### Source ID: 3

### [ Content Security Policy (CSP) Header Not Set ](https://www.zaproxy.org/docs/alerts/10038/)



##### Medium (High)

### Description

Content Security Policy (CSP) is an added layer of security that helps to detect and mitigate certain types of attacks, including Cross Site Scripting (XSS) and data injection attacks. These attacks are used for everything from data theft to site defacement or distribution of malware. CSP provides a set of standard HTTP headers that allow website owners to declare approved sources of content that browsers should be allowed to load on that page — covered types are JavaScript, CSS, HTML frames, fonts, images and embeddable objects such as Java applets, ActiveX, audio and video files.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``


Instances: 3

### Solution

Ensure that your web server, application server, load balancer, etc. is configured to set the Content-Security-Policy header.

### Reference


* [ https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CSP ](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CSP)
* [ https://cheatsheetseries.owasp.org/cheatsheets/Content_Security_Policy_Cheat_Sheet.html ](https://cheatsheetseries.owasp.org/cheatsheets/Content_Security_Policy_Cheat_Sheet.html)
* [ https://www.w3.org/TR/CSP/ ](https://www.w3.org/TR/CSP/)
* [ https://w3c.github.io/webappsec-csp/ ](https://w3c.github.io/webappsec-csp/)
* [ https://web.dev/articles/csp ](https://web.dev/articles/csp)
* [ https://caniuse.com/#feat=contentsecuritypolicy ](https://caniuse.com/#feat=contentsecuritypolicy)
* [ https://content-security-policy.com/ ](https://content-security-policy.com/)


#### CWE Id: [ 693 ](https://cwe.mitre.org/data/definitions/693.html)


#### WASC Id: 15

#### Source ID: 3

### [ Cross-Origin-Resource-Policy Header Missing or Invalid ](https://www.zaproxy.org/docs/alerts/90004/)



##### Low (Medium)

### Description

Cross-Origin-Resource-Policy header is an opt-in header designed to counter side-channels attacks like Spectre. Resource should be specifically set as shareable amongst different origins.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health`
  * Method: `GET`
  * Parameter: `Cross-Origin-Resource-Policy`
  * Attack: ``
  * Evidence: ``
  * Other Info: ``


Instances: 1

### Solution

Ensure that the application/web server sets the Cross-Origin-Resource-Policy header appropriately, and that it sets the Cross-Origin-Resource-Policy header to 'same-origin' for all web pages.
'same-site' is considered as less secured and should be avoided.
If resources must be shared, set the header to 'cross-origin'.
If possible, ensure that the end user uses a standards-compliant and modern web browser that supports the Cross-Origin-Resource-Policy header (https://caniuse.com/mdn-http_headers_cross-origin-resource-policy).

### Reference


* [ https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Cross-Origin-Embedder-Policy ](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Cross-Origin-Embedder-Policy)


#### CWE Id: [ 693 ](https://cwe.mitre.org/data/definitions/693.html)


#### WASC Id: 14

#### Source ID: 3

### [ In Page Banner Information Leak ](https://www.zaproxy.org/docs/alerts/10009/)



##### Low (High)

### Description

The server returned a version banner string in the response content. Such information leaks may allow attackers to further target specific issues impacting the product and version in use.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: `There is a chance that the highlight in the finding is on a value in the headers, versus the actual matched string in the response body.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: `There is a chance that the highlight in the finding is on a value in the headers, versus the actual matched string in the response body.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: `There is a chance that the highlight in the finding is on a value in the headers, versus the actual matched string in the response body.`


Instances: 3

### Solution

Configure the server to prevent such information leaks. For example:
Under Tomcat this is done via the "server" directive and implementation of custom error pages.
Under Apache this is done via the "ServerSignature" and "ServerTokens" directives.

### Reference


* [ https://wstg.owasp.org/v4.1/4-Web_Application_Security_Testing/08-Testing_for_Error_Handling/ ](https://wstg.owasp.org/v4.1/4-Web_Application_Security_Testing/08-Testing_for_Error_Handling/)


#### CWE Id: [ 497 ](https://cwe.mitre.org/data/definitions/497.html)


#### WASC Id: 13

#### Source ID: 3

### [ Permissions Policy Header Not Set ](https://www.zaproxy.org/docs/alerts/10063/)



##### Low (Medium)

### Description

Permissions Policy Header is an added layer of security that helps to restrict from unauthorized access or usage of browser/client features by web resources. This policy ensures the user privacy by limiting or specifying the features of the browsers can be used by the web resources. Permissions Policy provides a set of standard HTTP headers that allow website owners to limit which features of browsers can be used by the page such as camera, microphone, location, full screen etc.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: ``


Instances: 3

### Solution

Ensure that your web server, application server, load balancer, etc. is configured to set the Permissions-Policy header.

### Reference


* [ https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Permissions-Policy ](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/Permissions-Policy)
* [ https://developer.chrome.com/blog/feature-policy/ ](https://developer.chrome.com/blog/feature-policy/)
* [ https://scotthelme.co.uk/a-new-security-header-feature-policy/ ](https://scotthelme.co.uk/a-new-security-header-feature-policy/)
* [ https://w3c.github.io/webappsec-feature-policy/ ](https://w3c.github.io/webappsec-feature-policy/)
* [ https://www.smashingmagazine.com/2018/12/feature-policy/ ](https://www.smashingmagazine.com/2018/12/feature-policy/)


#### CWE Id: [ 693 ](https://cwe.mitre.org/data/definitions/693.html)


#### WASC Id: 15

#### Source ID: 3

### [ Server Leaks Version Information via "Server" HTTP Response Header Field ](https://www.zaproxy.org/docs/alerts/10036/)



##### Low (High)

### Description

The web/application server is leaking version information via the "Server" HTTP response header. Access to such information may facilitate attackers identifying other vulnerabilities your web/application server is subject to.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: ``
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: `nginx/1.31.7`
  * Other Info: ``


Instances: 5

### Solution

Ensure that your web server, application server, load balancer, etc. is configured to suppress the "Server" header or provide generic details.

### Reference


* [ https://httpd.apache.org/docs/current/mod/core.html#servertokens ](https://httpd.apache.org/docs/current/mod/core.html#servertokens)
* [ https://learn.microsoft.com/en-us/previous-versions/msp-n-p/ff648552(v=pandp.10) ](https://learn.microsoft.com/en-us/previous-versions/msp-n-p/ff648552(v=pandp.10))
* [ https://www.troyhunt.com/shhh-dont-let-your-response-headers/ ](https://www.troyhunt.com/shhh-dont-let-your-response-headers/)


#### CWE Id: [ 497 ](https://cwe.mitre.org/data/definitions/497.html)


#### WASC Id: 13

#### Source ID: 3

### [ X-Content-Type-Options Header Missing ](https://www.zaproxy.org/docs/alerts/10021/)



##### Low (Medium)

### Description

The Anti-MIME-Sniffing header X-Content-Type-Options was not set to 'nosniff'. This allows older versions of Internet Explorer and Chrome to perform MIME-sniffing on the response body, potentially causing the response body to be interpreted and displayed as a content type other than the declared content type. Current (early 2014) and legacy versions of Firefox will use the declared content type (if one is set), rather than performing MIME-sniffing.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health`
  * Method: `GET`
  * Parameter: `x-content-type-options`
  * Attack: ``
  * Evidence: ``
  * Other Info: `This issue still applies to error type pages (401, 403, 500, etc.) as those pages are often still affected by injection issues, in which case there is still concern for browsers sniffing pages away from their actual content type.
At "High" threshold this scan rule will not alert on client or server error responses.`


Instances: 1

### Solution

Ensure that the application/web server sets the Content-Type header appropriately, and that it sets the X-Content-Type-Options header to 'nosniff' for all web pages.
If possible, ensure that the end user uses a standards-compliant and modern web browser that does not perform MIME-sniffing at all, or that can be directed by the web application/web server to not perform MIME-sniffing.

### Reference


* [ https://learn.microsoft.com/en-us/previous-versions/windows/internet-explorer/ie-developer/compatibility/gg622941(v=vs.85) ](https://learn.microsoft.com/en-us/previous-versions/windows/internet-explorer/ie-developer/compatibility/gg622941(v=vs.85))
* [ https://community.owasp.org/Security_Headers ](https://community.owasp.org/Security_Headers)


#### CWE Id: [ 693 ](https://cwe.mitre.org/data/definitions/693.html)


#### WASC Id: 15

#### Source ID: 3

### [ Storable and Cacheable Content ](https://www.zaproxy.org/docs/alerts/10049/)



##### Informational (Medium)

### Description

The response contents are storable by caching components such as proxy servers, and may be retrieved directly from the cache, rather than from the origin server by the caching servers, in response to similar requests from other users. If the response data is sensitive, personal or user-specific, this may result in sensitive information being leaked. In some cases, this may even result in a user gaining complete control of the session of another user, depending on the configuration of the caching components in use in their environment. This is primarily an issue where "shared" caching servers such as "proxy" caches are configured on the local network. This configuration is typically found in corporate or educational environments, for instance.

* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: `In the absence of an explicitly specified caching lifetime directive in the response, a liberal lifetime heuristic of 1 year was assumed. This is permitted by rfc7234.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: `In the absence of an explicitly specified caching lifetime directive in the response, a liberal lifetime heuristic of 1 year was assumed. This is permitted by rfc7234.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/api/health`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: `In the absence of an explicitly specified caching lifetime directive in the response, a liberal lifetime heuristic of 1 year was assumed. This is permitted by rfc7234.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/robots.txt`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: `In the absence of an explicitly specified caching lifetime directive in the response, a liberal lifetime heuristic of 1 year was assumed. This is permitted by rfc7234.`
* URL: http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml
  * Node Name: `http://dev-cloudguard-alb-1375521834.us-east-1.elb.amazonaws.com/sitemap.xml`
  * Method: `GET`
  * Parameter: ``
  * Attack: ``
  * Evidence: ``
  * Other Info: `In the absence of an explicitly specified caching lifetime directive in the response, a liberal lifetime heuristic of 1 year was assumed. This is permitted by rfc7234.`


Instances: 5

### Solution

Validate that the response does not contain sensitive, personal or user-specific information. If it does, consider the use of the following HTTP response headers, to limit, or prevent the content being stored and retrieved from the cache by another user:
Cache-Control: no-cache, no-store, must-revalidate, private
Pragma: no-cache
Expires: 0
This configuration directs both HTTP 1.0 and HTTP 1.1 compliant caching servers to not store the response, and to not retrieve the response (without validation) from the cache, in response to a similar request.

### Reference


* [ https://datatracker.ietf.org/doc/html/rfc7234 ](https://datatracker.ietf.org/doc/html/rfc7234)
* [ https://datatracker.ietf.org/doc/html/rfc7231 ](https://datatracker.ietf.org/doc/html/rfc7231)
* [ https://www.w3.org/Protocols/rfc2616/rfc2616-sec13.html ](https://www.w3.org/Protocols/rfc2616/rfc2616-sec13.html)


#### CWE Id: [ 524 ](https://cwe.mitre.org/data/definitions/524.html)


#### WASC Id: 13

#### Source ID: 3


