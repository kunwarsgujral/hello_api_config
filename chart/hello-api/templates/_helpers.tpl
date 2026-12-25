{{/*
The ConfigMap name ends in a short code made from its contents, so every change
of settings creates a new ConfigMap and old pods keep the one they started with.
*/}}
{{- define "hello-api.configName" -}}
{{ .Release.Name }}-{{ .Values.config | toJson | sha256sum | trunc 8 }}
{{- end }}

{{/*
Same idea for secrets: the code is made from the encrypted values.
*/}}
{{- define "hello-api.secretName" -}}
{{ .Release.Name }}-secret-{{ .Values.secrets | toJson | sha256sum | trunc 8 }}
{{- end }}
