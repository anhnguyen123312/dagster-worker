{{/*
Expand the name of the chart.
*/}}
{{- define "dagster-workers.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "dagster-workers.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "dagster-workers.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "dagster-workers.labels" -}}
helm.sh/chart: {{ include "dagster-workers.chart" . }}
{{ include "dagster-workers.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "dagster-workers.selectorLabels" -}}
app.kubernetes.io/name: {{ include "dagster-workers.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Worker labels
*/}}
{{- define "dagster-workers.workerLabels" -}}
{{- $root := .context }}
app.kubernetes.io/name: {{ include "dagster-workers.name" $root }}
app.kubernetes.io/instance: {{ $root.Release.Name }}
app.kubernetes.io/component: worker
{{ .worker.name }}: "true"
{{- end }}

{{/*
Worker selector labels
*/}}
{{- define "dagster-workers.workerSelectorLabels" -}}
{{- $root := .context }}
app.kubernetes.io/name: {{ include "dagster-workers.name" $root }}
app.kubernetes.io/instance: {{ $root.Release.Name }}
app: {{ include "dagster-workers.fullname" $root }}-{{ .worker.name }}
{{- end }}

{{/*
Worker fullname
*/}}
{{- define "dagster-workers.workerFullname" -}}
{{- $root := .context }}
{{- printf "%s-%s" (include "dagster-workers.fullname" $root) .worker.name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Get worker queue name (defaults to worker name)
*/}}
{{- define "dagster-workers.workerQueue" -}}
{{- if .worker.queue }}
{{- .worker.queue }}
{{- else }}
{{- .worker.name }}
{{- end }}
{{- end }}

{{/*
Get worker resources (merge with defaults)
*/}}
{{- define "dagster-workers.workerResources" -}}
{{- $root := .context }}
{{- if .worker.resources }}
{{- toYaml .worker.resources }}
{{- else }}
{{- toYaml $root.Values.defaultResources }}
{{- end }}
{{- end }}

{{/*
Get worker nodeSelector (merge with global)
*/}}
{{- define "dagster-workers.workerNodeSelector" -}}
{{- $root := .context }}
{{- if .worker.nodeSelector }}
{{- toYaml .worker.nodeSelector }}
{{- else }}
{{- toYaml $root.Values.global.nodeSelector }}
{{- end }}
{{- end }}

{{/*
Get worker tolerations (merge with global)
*/}}
{{- define "dagster-workers.workerTolerations" -}}
{{- $root := .context }}
{{- if .worker.tolerations }}
{{- toYaml .worker.tolerations }}
{{- else }}
{{- toYaml $root.Values.global.tolerations }}
{{- end }}
{{- end }}

{{/*
Get worker HPA config (merge with defaults)
*/}}
{{- define "dagster-workers.workerHPA" -}}
{{- $root := .context }}
{{- $defaultHPA := $root.Values.defaultHPA }}
{{- if .worker.hpa }}
{{- $defaultHPA = merge $defaultHPA .worker.hpa }}
{{- end }}
{{- toYaml $defaultHPA }}
{{- end }}
