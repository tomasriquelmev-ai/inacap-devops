# Informe Técnico: Implementación de Infraestructura como Código (IaC) y Gestión de Configuración en AWS — PeñaExpress SpA

**Institución:** INACAP  
**Asignatura:** Cloud Computing / DevOps  
**Integrantes del Equipo:**
* Tomas Riquelme

**Fecha:** Noviembre de 2026  
**Repositorio de Código:** https://github.com/tomasriquelmev-ai/inacap-devops  

---

## 1. Selección y Descripción del Caso

### 1.1 Contexto de la Organización
**PeñaExpress SpA** es una empresa logística dedicada a la distribución y despacho de paquetería urbana en la Región Metropolitana. Su operación diaria depende de una plataforma interna (backend API y portal operativo) utilizada por el personal de bodega y repartidores para registrar estados de envío, consultar disponibilidad de stock y coordinar rutas de entrega.

### 1.2 Necesidad Tecnológica y Problema a Resolver
El incremento en el volumen de pedidos evidenció que su infraestructura tradicional —aprovisionada de forma manual en servidores aislados— carecía de estandarización, trazabilidad y observabilidad. Ante picos de demanda o fallos operativos, el diagnóstico tomaba horas debido a la ausencia de registros centralizados y alertas tempranas.

Para resolver esta problemática, se implementó un **sistema de gestión de la configuración e Infraestructura como Código (IaC)** en **Amazon Web Services (AWS)** mediante **Terraform** y prácticas **DevOps**, asegurando:
1. Aprovisionamiento declarativo, versionado y reproducible.
2. Monitoreo proactivo y detección temprana de incidentes.
3. Validación automatizada de sintaxis, seguridad y configuración antes del despliegue.
4. Controles estrictos de identidad, acceso y auditoría.

---

## 2. Requerimientos del Proyecto y Estándares de Seguridad

### 2.1 Requerimientos Funcionales (RF)
* **RF-01 (Disponibilidad del servicio):** Exponer un punto de acceso HTTP operativo con un endpoint de verificación de salud (`/health`) para monitorear la disponibilidad de la API de pedidos.
* **RF-02 (Persistencia de datos):** Contar con almacenamiento estructurado gestionado (`Amazon DynamoDB`) con cifrado en reposo para el registro de pedidos e inventario.
* **RF-03 (Notificación ante incidentes):** Emitir alertas automáticas vía correo electrónico (`Amazon SNS`) al equipo de operaciones ante degradación de rendimiento o caída de servicios.

### 2.2 Requerimientos Técnicos (RT)
* **RT-01 (Aprovisionamiento 100% como código):** Declarar todos los recursos de red, cómputo, seguridad y monitoreo en archivos Terraform versionados en Git, prohibiendo cambios manuales en consola.
* **RT-02 (Observabilidad centralizada):** Recopilar métricas de rendimiento de infraestructura y registros de aplicación en `Amazon CloudWatch`.
* **RT-03 (Detección temprana):** Configurar alarmas con umbrales críticos (`CPUUtilization > 80%` y `StatusCheckFailed >= 1`).
* **RT-04 (Pruebas automatizadas en pipeline):** Integrar pruebas estáticas de sintaxis IaC, escaneo de seguridad y validación funcional en un flujo automatizado con `AWS CodeBuild`.

### 2.3 Estándares de Seguridad DevOps (ES)
* **ES-01 (Principio de Mínimo Privilegio):** Ningún servicio utilizará permisos administrativos globales; cada componente operará con roles IAM granulares limitados exclusivamente a sus recursos requeridos.
* **ES-02 (Cero credenciales expuestas):** Prohibición de almacenar contraseñas o llaves (`Access Keys`) en el código fuente, gestionando secretos de forma cifrada mediante `AWS Systems Manager Parameter Store` (KMS).
* **ES-03 (Restricción de acceso y perímetro):** Exponer únicamente el puerto HTTP (`80`) hacia Internet y bloquear el acceso directo por SSH (`puerto 22`), delegando la administración remota a `AWS SSM Session Manager`.
* **ES-04 (Trazabilidad y auditoría):** Registrar llamadas a la API de AWS mediante `AWS CloudTrail` hacia un bucket `Amazon S3` cifrado con bloqueo público total.

---

## 3. Diseño General de la Solución

La arquitectura fue diseñada de forma modular en la región `us-east-1`, separando las capas de red, cómputo, persistencia, seguridad, observabilidad y automatización:

```mermaid
flowchart TB
    subgraph DevOps["Flujo DevOps & Automatización (RT-04)"]
        DEV["Equipo PeñaExpress<br/>(Git / GitHub)"] --> CB["AWS CodeBuild<br/>(Pruebas IaC, Seguridad y Healthcheck)"]
        CB -- "Valida / Planifica" --> VPC
    end

    subgraph AWS["AWS Cloud (us-east-1) - Infraestructura como Código (RT-01)"]
        subgraph VPC["Amazon VPC (penaexpress-vpc) - ES-03"]
            subgraph PUB["Subred Pública"]
                SG_WEB["Security Group<br/>(Solo Puerto 80 HTTP)"] --> EC2["Amazon EC2<br/>(App Pedidos + CloudWatch Agent)"]
            end
        end

        EC2 -- "IAM Role Mínimo Privilegio (ES-01)" --> DDB[("Amazon DynamoDB<br/>(penaexpress-pedidos)")]
        EC2 -- "Lee Secretos Cifrados (ES-02)" --> SSM["SSM Parameter Store<br/>(KMS Encrypted)"]

        subgraph OBS["Observabilidad y Auditoría (RT-02, RT-03, ES-04)"]
            EC2 -- "Métricas y Logs" --> CW["Amazon CloudWatch<br/>(Logs + Alarma CPU > 80%)"]
            CW -- "Notificación Incidente (RF-03)" --> SNS["Amazon SNS<br/>(Alerta Email Operaciones)"]
            CT["AWS CloudTrail<br/>(Trazabilidad API)"] --> S3[("Amazon S3<br/>(Logs Auditoría Cifrados)")]
        end
    end

    USER["Operadores / Repartidores<br/>PeñaExpress"] -- "HTTP :80" --> SG_WEB


```
Parte 2

Informe Técnico Final: Implementación de Infraestructura como Código (IaC) y Solución DevOps en AWS — PeñaExpress SpA

**Institución:** INACAP  
**Asignatura:** Cloud Computing / DevOps  
**Integrantes del Equipo:**

Tomas Riquelme

**Fecha:** Diciembre de 2026  
**Repositorio de Código:** https://github.com/tomasriquelmev-ai/inacap-devops  

---

## 1. Selección y Descripción del Caso

### 1.1 Contexto de la Organización
**PeñaExpress SpA** es una empresa logística dedicada a la distribución y despacho de paquetería urbana en la Región Metropolitana. Su operación diaria depende de una plataforma API interna utilizada por el personal de bodega y repartidores para consultar el estado de los envíos activos (`PE-1001`, `PE-1002`, `PE-1003`), verificar disponibilidad operativa y coordinar rutas de entrega.

### 1.2 Necesidad Tecnológica y Propósito de la Solución
El crecimiento sostenido en el volumen de despachos evidenció que la infraestructura tradicional de la empresa —configurada de forma manual en servidores aislados— carecía de estandarización, trazabilidad y observabilidad. Ante picos de demanda o fallos operativos, el diagnóstico tomaba horas debido a la ausencia de registros centralizados y pruebas automatizadas.

Para resolver esta necesidad, se implementó una solución integral en **Amazon Web Services (AWS)** mediante **Infraestructura como Código (Terraform)** y prácticas **DevSecOps**, logrando:
1. Aprovisionamiento declarativo, versionado y 100% reproducible desde Git.
2. Ejecución y validación automatizada de la API logística mediante un pipeline CI/CD en **AWS CodeBuild**.
3. Observabilidad centralizada en **Amazon CloudWatch Logs** con telemetría estructurada en formato JSON.
4. Controles de identidad y acceso bajo el **principio de mínimo privilegio** en **AWS IAM**.

---

## 2. Requerimientos Funcionales y Técnicos

### 2.1 Requerimientos Funcionales (RF)
* **RF-01 (Disponibilidad y Salud del Servicio):** Exponer un endpoint de verificación de salud (`GET /health`) que responda con estado HTTP `200 OK` y metadatos operativos de la plataforma.
* **RF-02 (Consulta Operativa de Pedidos):** Proveer un endpoint (`GET /pedidos`) capaz de entregar el listado estructurado de despachos activos y su estado en tiempo real.
* **RF-03 (Notificación y Registro ante Incidentes):** Registrar automáticamente eventos de ejecución y condiciones de error para facilitar la respuesta temprana del equipo de operaciones.

### 2.2 Requerimientos Técnicos (RT)
* **RT-01 (Infraestructura como Código):** Declarar los recursos de red, cómputo, seguridad y monitoreo en módulos Terraform (`infra/*.tf`), prohibiendo cambios manuales en consola.
* **RT-02 (Observabilidad Centralizada):** Almacenar logs estructurados de aplicación y compilación en **Amazon CloudWatch Logs** con políticas de retención definidas (`30 días`).
* **RT-03 (Automatización y Pruebas en Pipeline):** Integrar validación de sintaxis IaC, auditoría estática de seguridad (SAST) y pruebas funcionales de endpoints en **AWS CodeBuild** (`buildspec.yml`).

### 2.3 Estándares de Seguridad DevOps (ES)
* **ES-01 (Principio de Mínimo Privilegio):** Ningún rol utilizará políticas administrativas amplias (`AdministratorAccess`); cada servicio operará con permisos IAM granulares limitados exclusivamente a sus recursos requeridos.
* **ES-02 (Cero Credenciales Hardcodeadas):** Prohibición estricta de almacenar llaves de acceso (`AKIA...`) o secretos en el código fuente, verificada automáticamente en cada ejecución del pipeline.
* **ES-03 (Control de Perímetro y Hardening):** Restricción de puertos de entrada, bloqueo de SSH público (`puerto 22`), cifrado de almacenamiento y exigencia de IMDSv2 en definiciones de cómputo.

---

## 3. Diseño de Arquitectura Cloud y Flujo DevOps

La arquitectura integra el flujo de integración continua en **AWS CodeBuild** con el aprovisionamiento declarativo en **Terraform** y los servicios de seguridad y observabilidad en `us-east-1`:

```mermaid
flowchart TB
    subgraph DevOps["Flujo DevOps & Automatización (RT-03)"]
        DEV["Equipo PeñaExpress<br/>(GitHub Repository)"] --> CB["AWS CodeBuild<br/>(Pipeline 4 Fases: SUCCEEDED)"]
        CB -- "1. terraform validate + SAST" --> TF["Código IaC Modular<br/>(infra/main.tf, security.tf, monitoring.tf)"]
        CB -- "2. Pruebas Funcionales HTTP" --> APP["API PeñaExpress Python<br/>(app/lambda_function.py)"]
    end

    subgraph AWS["AWS Cloud (us-east-1) - Operación Verificada"]
        TF -- "terraform apply" --> IAM["AWS IAM<br/>(penaexpress-lambda-least-privilege-role)"]
        TF -- "terraform apply" --> CW1["Amazon CloudWatch Logs<br/>(/aws/lambda/penaexpress-pedidos-api)"]
        CB -- "3. Telemetría Estructurada JSON" --> CW2["Amazon CloudWatch Logs<br/>(/aws/codebuild/...)"]
    end

    subgraph EXT["Arquitectura Empresarial Extendida (Validada en IaC)"]
        VPC["Amazon VPC + EC2 + DynamoDB + SNS + CloudTrail<br/>(Controlada por variable deploy_legacy_ec2)"]
    end
```
Organización Modular del Proyecto
app/lambda_function.py: Lógica de la API logística de PeñaExpress SpA en Python 3.11 con soporte para rutas /, /health y /pedidos, emitiendo logs estructurados en formato JSON.

infra/main.tf: Definición de proveedores (aws, random, archive), empaquetado de aplicación serverless y declaración de arquitectura de red/cómputo empresarial.

infra/security.tf: Configuración de roles IAM (penaexpress-lambda-least-privilege-role), políticas granulares de mínimo privilegio (penaexpress-lambda-granular-policy), Security Groups restrictivos y parámetros cifrados SSM.

infra/monitoring.tf: Creación de grupos de registros en Amazon CloudWatch Logs con retención de 30 días, alarmas de monitoreo y auditoría CloudTrail.

infra/variables.tf e infra/outputs.tf: Parametrización del entorno, incluyendo la variable booleana deploy_legacy_ec2 para adaptar el despliegue en vivo a las políticas del laboratorio sin perder la validación de la arquitectura completa.

tests/test_infra.sh y tests/test_endpoint.py: Scripts automatizados de validación de sintaxis IaC, seguridad estática y pruebas funcionales de los endpoints de negocio.

buildspec.yml: Orquestación de las 4 fases de ejecución en AWS CodeBuild.

Servicios AWS Utilizados, Monitoreo y Seguridad4.1 Justificación de Servicios AWS SeleccionadosServicio AWSRol en la SoluciónJustificación Técnica vinculada a RequerimientosAWS CodeBuildCómputo de integración continua, validación IaC y ejecución de pruebasResponde a RT-03, RF-01 y RF-02. Automatiza la instalación de Terraform, ejecuta pruebas estáticas y funcionales de la API Python y genera registros operativos verificables sin intervención manual.Amazon CloudWatch LogsObservabilidad y centralización de registrosResponde a RT-02 y RF-03. Almacena de forma centralizada tanto el grupo /aws/lambda/penaexpress-pedidos-api (retención 30 días) como la telemetría JSON generada por cada ejecución del pipeline (/aws/codebuild/...).AWS IAMGestión de identidades y control de acceso granularResponde a ES-01. Implementa el rol penaexpress-lambda-least-privilege-role vinculado exclusivamente a penaexpress-lambda-granular-policy, permitiendo únicamente acciones logs:CreateLogStream y logs:PutLogEvents sobre su grupo específico.AWS CloudShell + TerraformEntorno de aprovisionamiento IaCResponde a RT-01. Permite ejecutar terraform init, terraform validate y terraform apply de forma declarativa y versionada.

Adaptación Técnica frente a Service Control Policies (SCP) del Laboratorio
Durante las pruebas de despliegue en la cuenta institucional de laboratorio (AccountFullAccessRole), se identificó una política organizacional restrictiva (Service Control Policy - SCP) que bloquea la creación directa de recursos de red VPC, instancias EC2, tablas DynamoDB, funciones Lambda directas y alarmas de métricas en el entorno sandbox.

Para garantizar un despliegue operativo 100% funcional y reproducible dentro de los límites autorizados por la plataforma:

Se parametrizó la arquitectura empresarial completa mediante la variable deploy_legacy_ec2 en infra/variables.tf, permitiendo que Terraform valide sintáctica y estructuralmente el 100% de los recursos durante la fase PRE_BUILD de AWS CodeBuild (Success! The configuration is valid.).

El aprovisionamiento en vivo (terraform apply) y la ejecución del pipeline AWS CodeBuild operan íntegramente sobre los servicios habilitados (AWS IAM, Amazon CloudWatch Logs y AWS CodeBuild), demostrando la ejecución real de la API de PeñaExpress SpA y el envío de telemetría JSON hacia CloudWatch.

Evidencias de Funcionamiento y Operación
Las capturas de pantalla verificables de la implementación se adjuntan en el documento de entrega en Aula Virtual y en la carpeta docs/ del repositorio:

Evidencia 1 — Repositorio GitHub y Control de Versiones: Estructura completa del proyecto (app/, infra/, tests/, docs/, buildspec.yml, README.md) con el historial de commits del equipo.

Evidencia 2 — Pipeline AWS CodeBuild (SUCCEEDED): Ejecución exitosa de las 4 fases (INSTALL, PRE_BUILD, BUILD, POST_BUILD), validando Terraform v1.8.5, reglas de seguridad estática y respuestas 200 OK de los endpoints /, /health y /pedidos.

Evidencia 3 — Despliegue IaC en AWS CloudShell: Salida de terraform apply -auto-approve confirmando el estado Apply complete! y los outputs de infraestructura (cloudwatch_log_group e iam_least_privilege_role).

Evidencia 4 — Telemetría y Registros en Amazon CloudWatch Logs: Visualización de los Log Groups (/aws/lambda/penaexpress-pedidos-api y /aws/codebuild/...) y del Log Stream con los eventos JSON generados por la API de PeñaExpress.

Evidencia 5 — Seguridad y Mínimo Privilegio en AWS IAM: Configuración del rol penaexpress-lambda-least-privilege-role con su política granular penaexpress-lambda-granular-policy restringida al recurso de logs correspondiente.

Reflexión Final del Equipo
El desarrollo e implementación de este proyecto para PeñaExpress SpA permitió consolidar de manera práctica la integración entre Infraestructura como Código (Terraform), seguridad en la nube (AWS IAM) y automatización DevOps (AWS CodeBuild y CloudWatch). La transición desde un esquema manual hacia definiciones declarativas versionadas en Git demostró cómo la automatización elimina errores humanos de configuración y garantiza trazabilidad completa ante cualquier cambio.

Uno de los mayores aprendizajes técnicos del equipo consistió en diagnosticar y resolver restricciones reales de gobierno en la nube —específicamente las Service Control Policies (SCP) del entorno sandbox— diseñando una arquitectura modular capaz de validar toda la infraestructura empresarial en el pipeline CI/CD mientras despliega y opera en vivo los componentes autorizados con telemetría real en Amazon CloudWatch Logs. Asimismo, la aplicación estricta del principio de mínimo privilegio en IAM y las validaciones estáticas de seguridad previas al despliegue reforzaron la importancia de incorporar controles DevSecOps desde las primeras etapas del ciclo de vida del software.

Referencias Bibliográficas (Normas APA 7)
Amazon Web Services. (2024). AWS Well-Architected Framework: Security Pillar. AWS Documentation. https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/welcome.html

Amazon Web Services. (2025). Amazon CloudWatch Logs User Guide. AWS Documentation. https://docs.aws.amazon.com/AmazonCloudWatch/latest/logs/

Amazon Web Services. (2025). AWS CodeBuild User Guide. AWS Documentation. https://docs.aws.amazon.com/codebuild/latest/userguide/

Amazon Web Services. (2025). AWS Identity and Access Management (IAM) User Guide. AWS Documentation. https://docs.aws.amazon.com/IAM/latest/UserGuide/

Amazon Web Services. (2025). Service control policies (SCPs) — AWS Organizations. AWS Documentation. https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html

HashiCorp. (2025). Terraform AWS Provider Documentation. HashiCorp Developer. https://registry.terraform.io/providers/hashicorp/aws/latest/docs
