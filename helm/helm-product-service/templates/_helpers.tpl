{{- define "helm-product-service.fullname" -}}
product-service
{{- end}}

{{- define "helm-product-service.common-labels" -}}
app.kubernetes.io/name: {{ include "helm-product-service.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end}}