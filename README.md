# Apollo Hospitals | Milestone Project 4

[Open the executed notebook](Apollo_Analysis.ipynb)

This project examines 75,000 appointment records from 2022 to 2024 and 320 doctor profiles. The notebook answers 21 questions covering appointment volume, no-shows, reminders, patient demographics, financial performance and service quality.

## Findings

- Among 72,652 eligible appointments, 15.94% were missed. Scheduled bookings were excluded.
- The no-show rate was 30.16% without reminders and 11.41% with SMS, WhatsApp and a call. Testing would help establish the effect of reminders.
- Completed visits generated ₹7.39 crore. The ₹1.97 crore in listed fees for missed appointments is a potential opportunity estimate. Actual losses are unknown.
- Consultation duration had almost no linear association with satisfaction. Doctor experience showed a weak positive association with average fees charged.

## Reproduce the analysis

The notebook includes saved tables and charts. To rerun it, obtain the original course files from the authorised source and place them beside the notebook.

- `apollo_appointments_fact.csv`
- `apollo_doctors_dim.csv`

Use Python 3 with Jupyter, pandas, NumPy and Matplotlib. Install the dependencies with `python -m pip install jupyter pandas numpy matplotlib`. Open the notebook in Jupyter, restart the kernel and run all cells in order.

## Interpretation

Rates count appointments. Financial and service quality metrics use completed appointments. Doctor experience comes from the doctor table joined on doctor ID. First-visit labels, inconsistent patient demographics and conflicting daily utilisation records limit some comparisons. The notebook documents how each was handled.
