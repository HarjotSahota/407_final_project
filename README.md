## Results / Data Collected

### Summary of Simulation Results
<img width="743" height="209" alt="Screenshot 2026-04-01 at 11 44 46 AM" src="https://github.com/user-attachments/assets/bb51def7-f465-4cbf-8221-09f5c70a59ce" />



- Population size: **N = 454**  
- True mean: **2.381718 assists per game**

---

### MSE Comparison

<img width="1710" height="975" alt="image" src="https://github.com/user-attachments/assets/448f417e-0772-40ff-bfa4-a6705e666a2b" />


Stratified sampling consistently produces lower MSE compared to simple random sampling (SRS) across all sample sizes.

---

### Assists per Game by Position

<img width="1710" height="975" alt="image" src="https://github.com/user-attachments/assets/ef11ee3d-269b-420a-a6d2-2edb4013e586" />


Guards have higher assists per game than forwards and centers, which supports the use of stratified sampling by position.

---

### Sample of Cleaned Data

<img width="610" height="319" alt="Screenshot 2026-04-01 at 11 46 07 AM" src="https://github.com/user-attachments/assets/c3453288-e3a6-4def-8bd2-9c9dab91eda5" />


---

### Position Summary

| Position | Count | Mean APG | SD |
|----------|------|----------|----|
| Center   | 47   | 1.80     | 1.85 |
| Forward  | 175  | 1.80     | 1.37 |
| Guard    | 232  | 2.94     | 1.98 |

---

### Key Findings

- Stratified sampling performs better than SRS (lower variance and MSE)
- Increasing sample size reduces MSE for both methods
- Guards have higher assists, making stratification effective
- Stratified sampling improves estimation accuracy by accounting for position differences
