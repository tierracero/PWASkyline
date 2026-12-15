# Icon helper JavaScriptKit compile correction

The supplied WASM build log reports two ambiguous dynamicMember reads (firstChild/ownerDocument) and inference of .null against ConvertibleToJSValue. Installed JavaScriptKit exposes both function and JSValue dynamic-member overloads, requiring type context for bare reads.

Reviewed plan: keep the UI design unchanged; import JavaScriptKit explicitly, annotate both locals as JSValue, and qualify JSValue.null. Source scope UButtons.swift only; IDs SWWEB-001/002. Record the supplied build failure and correction in the existing architecture/archive verification facts. No dependency, theme, consumer or generated changes.

Audit: inspect overload definitions, focused correction diff, whitespace and preservation hashes. No build/test/compiler command is authorized by this error-check request; report the source correction and ask only if a build is to be run.
