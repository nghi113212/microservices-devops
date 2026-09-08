{{- define "helm-inventory-service.fullname" -}}
inventory-service
{{- end}}

{{- define "helm-inventory-service.common-labels" -}}
app.kubernetes.io/name: {{ include "helm-inventory-service.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end}}