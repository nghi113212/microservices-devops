{{- define "helm-frontend.fullname" -}}
frontend
{{- end}}

{{- define "helm-frontend.common-labels" -}}
app.kubernetes.io/name: {{ include "helm-frontend.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end}}