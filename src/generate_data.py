from pathlib import Path
import numpy as np
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"
DATA_DIR.mkdir(exist_ok=True)

rng = np.random.default_rng(42)
months = pd.date_range("2024-12-01", "2026-12-01", freq="MS")

plans = pd.DataFrame({
    "plan_id": [1, 2, 3, 4],
    "plan_name": ["Starter", "Professional", "Business", "Enterprise"],
    "monthly_base_price": [99, 299, 799, 2499]
})
prices = dict(zip(plans["plan_id"], plans["monthly_base_price"]))

customers = []
subscriptions = []
events = []
monthly_revenue = []

def add_event(subscription_id, month, event_type,
              old_plan, new_plan, old_mrr, new_mrr):
    events.append({
        "event_id": len(events) + 1,
        "subscription_id": subscription_id,
        "event_date": month,
        "event_type": event_type,
        "previous_plan_id": old_plan,
        "new_plan_id": new_plan,
        "previous_mrr": old_mrr / 100,
        "new_mrr": new_mrr / 100,
        "mrr_change": (new_mrr - old_mrr) / 100
    })

for customer_id in range(1, 301):
    segment = rng.choice(["SMB", "Mid-Market", "Enterprise"],
                         p=[0.60, 0.30, 0.10])
    industry = rng.choice(["Technology", "Retail", "Healthcare",
                           "Finance", "Education", "Manufacturing",
                           "Professional Services"])
    country = rng.choice(["United States", "Canada", "United Kingdom"],
                         p=[0.75, 0.15, 0.10])
    start = months[0] if customer_id <= 75 else rng.choice(months[1:])
    start = pd.Timestamp(start)

    customers.append({
        "customer_id": customer_id,
        "customer_name": f"Company {customer_id:04d}",
        "segment": segment,
        "industry": industry,
        "country": country,
        "acquisition_date": start
    })

    subscription_id = customer_id
    if segment == "SMB":
        plan = int(rng.choice([1, 2], p=[0.65, 0.35]))
    elif segment == "Mid-Market":
        plan = int(rng.choice([2, 3], p=[0.40, 0.60]))
    else:
        plan = 4

    initial_plan = plan
    frequency = rng.choice(["Monthly", "Annual"], p=[0.55, 0.45])
    term_months = 1 if frequency == "Monthly" else 12
    discount = int(rng.choice([0, 5, 10, 15, 20],
                              p=[0.40, 0.15, 0.20, 0.15, 0.10]))

    active = True
    mrr = prices[plan] * (100 - discount)  # integer cents
    next_renewal = start + pd.DateOffset(months=term_months)

    add_event(subscription_id, start, "New Subscription",
              None, plan, 0, mrr)

    for month in months[months >= start]:
        if month > start:
            if not active:
                if rng.random() < 0.035:
                    active = True
                    mrr = prices[plan] * (100 - discount)
                    next_renewal = month + pd.DateOffset(months=term_months)
                    add_event(subscription_id, month, "Reactivation",
                              plan, plan, 0, mrr)

            else:
                if month == next_renewal:
                    churn_probability = 0.018 if frequency == "Monthly" else 0.13
                    if rng.random() < churn_probability:
                        add_event(subscription_id, month, "Cancellation",
                                  plan, plan, mrr, 0)
                        active = False
                        mrr = 0
                        next_renewal = pd.NaT
                    else:
                        add_event(subscription_id, month, "Renewal",
                                  plan, plan, mrr, mrr)
                        next_renewal = month + pd.DateOffset(months=term_months)

                if active:
                    old_plan, old_mrr = plan, mrr
                    change = rng.random()

                    if change < 0.025 and plan < 4:
                        plan += 1
                        event_type = "Upgrade"
                    elif change > 0.985 and plan > 1:
                        plan -= 1
                        event_type = "Downgrade"

                    if plan != old_plan:
                        mrr = prices[plan] * (100 - discount)
                        add_event(subscription_id, month, event_type,
                                  old_plan, plan, old_mrr, mrr)

        monthly_revenue.append({
            "subscription_id": subscription_id,
            "month_start": month,
            "plan_id": plan,
            "billing_frequency": frequency,
            "discount_pct": discount,
            "is_active": int(active),
            "next_renewal_date": next_renewal,
            "mrr": mrr / 100
        })

    subscriptions.append({
        "subscription_id": subscription_id,
        "customer_id": customer_id,
        "initial_plan_id": initial_plan,
        "plan_id": plan,
        "start_date": start,
        "billing_frequency": frequency,
        "discount_pct": discount,
        "status": "Active" if active else "Cancelled",
        "next_renewal_date": next_renewal
    })

events_df = pd.DataFrame(events)
events_df["previous_plan_id"] = events_df["previous_plan_id"].astype("Int64")
revenue_df = pd.DataFrame(monthly_revenue)

dates = pd.DataFrame({
    "date": pd.date_range("2024-12-01", "2026-12-31")
})
dates["year"] = dates["date"].dt.year
dates["month"] = dates["date"].dt.month
dates["month_name"] = dates["date"].dt.strftime("%B")
dates["quarter"] = dates["date"].dt.quarter
dates["year_month"] = dates["date"].dt.strftime("%Y-%m")

datasets = {
    "customers": pd.DataFrame(customers),
    "plans": plans,
    "subscriptions": pd.DataFrame(subscriptions),
    "subscription_events": events_df,
    "monthly_revenue": revenue_df,
    "date_dimension": dates
}

# Reconcile monthly snapshots against all changes in MRR.
ending_mrr = revenue_df.groupby("month_start")["mrr"].sum().reindex(months)
changes = events_df.groupby("event_date")["mrr_change"].sum().reindex(months, fill_value=0)
assert np.allclose(ending_mrr, changes.cumsum(), rtol=0, atol=0.0001)
assert not revenue_df.duplicated(["subscription_id", "month_start"]).any()

for name, df in datasets.items():
    df.to_csv(DATA_DIR / f"{name}.csv", index=False, date_format="%Y-%m-%d", float_format="%.2f")
    print(f"{name:<25} {len(df):>6,} records")

print("MRR reconciliation: PASS")
print(f"December 2026 MRR: ${ending_mrr.iloc[-1]:,.2f}")
print("Data generation completed successfully.")
