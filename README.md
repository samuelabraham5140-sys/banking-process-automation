# Banking Process Automation

Built a robotic process automation registry for banking consultants who deploy software bots to handle repetitive tasks. Banks have tons of manual processes - account reconciliation, compliance reporting, customer onboarding workflows - and RPA consultants analyze these processes, build bots to automate them, then monitor performance over time.

Workflow records track each automation project from initial analysis through active bot deployment. Analysis data captures how many manual steps were identified and scores the automation opportunity. Performance metrics log tasks completed, error rates, and time savings for each measurement period.

Pretty straightforward implementation with three maps: workflows for project metadata, workflow-analysis for the upfront assessment work, and bot-performance for ongoing metrics. Separating analysis from performance made sense because analysis happens once at the start, but performance tracking is continuous.

The contract uses sequential IDs for workflow tracking and supports status updates as projects move from analyzing to development to active deployment.
