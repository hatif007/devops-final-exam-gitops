vim devops-final-exam/templates/_helpers.tpl
  {{/* This is a comment - Generate basic labels */}}
  {{- define "devops.labels" }}
  app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}

{{- end }}
  
 

