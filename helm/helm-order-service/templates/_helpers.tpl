{{- define "helm-order-service.fullname" -}}
order-service
{{- end}}

{{- define "helm-order-service.common-labels" -}}
app.kubernetes.io/name: {{ include "helm-order-service.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end}}