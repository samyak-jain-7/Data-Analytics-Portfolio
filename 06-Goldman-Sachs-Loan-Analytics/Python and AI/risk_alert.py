import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

loans = pd.read_csv("loans_clean.csv")

# print(loans.columns.to_list())
# print(len(pd))

open_statuses = ["Current", "In Grace Period", "Late (16-30 days)", "Late (31-120 days)"]
open_loans = loans[loans["loan_status"].isin(open_statuses)]
# print(len(open_loans))
is_late = open_loans["loan_status"] == "Late (31-120 days)"
# print(is_late.sum())
# print(open_loans.columns.tolist())
grades = ["E", "F", "G"]
grade_flag = open_loans["grade"].isin(grades)
pti_flag = open_loans["PTI"] > 0.15
grade_and_pti = grade_flag & pti_flag
# print(grade_and_pti.sum())

watchlist_flag = grade_and_pti | is_late
watchlist = open_loans[watchlist_flag].copy()
# print(len(watchlist))
watchlist["priority"] = 2
watchlist.loc[watchlist["loan_status"] == "Late (31-120 days)", "priority"] =1
print(watchlist["priority"].value_counts())
watchlist = watchlist.sort_values(by=["priority","funded_amount"], ascending=[True, False])
# watchlist.to_csv("high_risk_watchlist.csv", index=False)
state_counts = watchlist.groupby("state").size()
# print(state_counts.sum())

state_amounts = watchlist.groupby("state")["funded_amount"].sum()
# print(state_amounts.sum())
# print(watchlist["funded_amount"].sum())
state_summary = pd.DataFrame({"amount_at_risk": state_amounts, "loan_count": state_counts})
# print(state_summary.head(5))

grades_count = watchlist.groupby("grade").size()
# print(grades_count.sum())
grades_amount = watchlist.groupby("grade")["funded_amount"].sum()
# print(grades_amount.sum())
grades_summary = pd.DataFrame({"amount_at_risk": grades_amount, "loan_count": grades_count})
# print(grades_summary.sort_values(by="amount_at_risk", ascending= False).head(5))

loan_status_count =  watchlist.groupby("loan_status").size()
loan_status_amount = watchlist.groupby("loan_status")["funded_amount"].sum()
# print(loan_status_amount.sum())
# print(loan_status_count.loc["Late (31-120 days)"])

status_summary = pd.DataFrame({"amount_at_risk": loan_status_amount, "loan_count": loan_status_count})
# print(status_summary.head())

status_section = "Watchlist by loan status\n" + status_summary.to_string()
print(status_section)

state_section = "Watchlist by state\n" + state_summary.to_string()
print(state_summary)

grade_section = "Watchlist by grade\n" + grades_summary.to_string()
print(grade_section)

alert_instruction = (
    "Write a short weekly watchlist alert for loan officers using only the aggregate tables below. "
    "Identify the state with the highest amount at risk and report its dollar amount. "
    "Report how many watchlist loans are 31–120 days late and their total funded amount. "
    "Recommend one follow-up action for the late loans. "
    "The three tables describe the same loans grouped in different ways. "
    "Use the status table for any overall total so each loan is counted once."
)
with open("risk_summary.txt","w", encoding="utf-8") as f:
    f.write(alert_instruction + "\n\n")
    f.write(status_section + "\n\n" + state_section + "\n\n" + grade_section)


top_states = state_summary.sort_values(by="amount_at_risk", ascending= False).head(10)
print(top_states)

    
fig, ax = plt.subplots()
ax.barh(y=top_states.index, width=top_states["amount_at_risk"]/1_000_000)
ax.invert_yaxis()
ax.set_title("Top 10 States by Watchlist Amount at Risk")
ax.set_xlabel("Funded amount at risk ($ millions)")
ax.set_ylabel("State")
fig.tight_layout()
fig.savefig("risk_by_state.png", dpi=150)
plt.show()
print(top_states)