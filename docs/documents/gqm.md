# **BAD BLOOD: GQM DOCUMENT**

# **1 \- Purpose of the measurement goals**

In general, the measurement goals defined in this document aim to monitor the performance of the game’s development process and its efficiency in the production environment, allowing better decisions to be taken and improvements to be implemented.

# **2 \- Stakeholders**

## **2.1 Internal stakeholders**

Given that, at the date of writing of this document, the development team consists of only the founder himself, said contributor plays both the role of **Product Owner** and the role of the **Development Team** as a whole. Those roles are responsible for taking crucial product decisions, development and management.

## **2.2 External stakeholders**

Though the product’s management and/or development don’t depend directly on the external stakeholders, they are heavily influenced by them, given the product is thought and designed with such people in mind.  
Furthermore, given the game’s context, the external stakeholders are mainly its players, whose experience ultimately determines whether the product delivers value. 

# **3 \- Goals definitions**

## **3.1 Development monitoring**

### **3.1.1 Requirement implementation rate (G01)**

The development team must aim to deliver all the planned requirements at the end of each sprint, avoiding delays and rework. Outside of that, achieving this goal can help personnel responsible for marketing and advertising the game publish more accurate and trustworthy release dates.

### **3.1.2 Code quality (G02)**

In order to satisfactorily achieve the goals mentioned in the vision document and keep players engaged and satisfied with the experience, the development team must aim to keep the source code’s quality high enough to avoid game-breaking bugs or serious data-related issues that could potentially interfere in user’s experience and/or require rework.  
Some methods like performing automated unit tests and the usage of Roblox’s error report in the creator dashboard will be used by developers to achieve this goal.

## **3.2 Production monitoring**

Production monitoring goals focus on keeping the experience engaging and interesting to old players as well as inviting to new ones.

### **3.2.1 Player retention (G03)**

The game must be able to provide enough value to keep old players coming back. Whether through new updates introducing mechanics or temporary rewards, the stakeholders must work to keep the “feel” of the experience always as fresh as possible so players don’t get bored.  
This goal can also help evaluate whether currently implemented progression systems, rewards and updates are having the desired effect.

### **3.2.2 Average session length (G04)**

Players must feel naturally willing to stay longer in the game particularly after major updates.

### **3.2.3 Revenue per paying user, ARPPU (G05)**

The game must provide enough value to progressively increase revenue per paying user (potentially establishing a solid commercial relationship with these users), particularly after updates that feature paid content, as well as converting not paying users to paying users. The game’s monetization method’s efficiency could be related to how well it achieves this goal.

# **4 \- GQM tables**

The following tables associate the previously defined goals with questions and their respective metrics.

## **4.1 Evaluate development efficiency**

Goal 1 (G01):

| GQM element | Definition |
| :---- | :---- |
| Goal | Evaluate the efficiency of the development process. |
| Question 1 | Are sprint requirements being completed as planned? |
| Metric 1 | Requirement implementation rate (%) / $RIR\ =\ \frac{Completed\ requirements}{Planned\ requirements}\cdot 100$ |

It’s important to note that “completed requirements” follow the definition of done (DoD) for requirements, specified on the **README.md** file in the game’s remote repository. On the other hand, planned requirements are the requirements set to be completed for that specific sprint. **Technical debts don’t apply.**

Goal 2 (G02):

| GQM element | Definition |
| :---- | :---- |
| Goal | Evaluate the quality of the products produced during the development phase. |
| Question 2 | How frequently does the development process produce defects? |
| Metric 2 | Defect density and test failure rate (%) /$DD=\frac{number\ of\ defects}{1000\ lines\ of\ code}$ and $TFR\ =\frac{Failed\ tests}{Executed\ tests}\cdot 100$ |

## **4.2 Evaluate player engagement**

Goal 3 (G03):

| GQM element | Definition |
| :---- | :---- |
| Goal 3 | Evaluate the effectiveness of the game’s engagement mechanisms |
| Question 3 | Are players returning after their initial experience? |
| Metric 3 | D1, D7 and D30 retention (%), provided by the Roblox creator dashboard. |

Goal 4 (G04):

| GQM element | Definition |
| :---- | :---- |
| Goal 4 | Evaluate how much time players spend in the game. |
| Question 4 | How long do players typically engage with the experience? |
| Metric 4 | Average session length (minutes), provided by the Roblox creator dashboard. |

## **4.3 Evaluate monetization effectiveness**

| GQM element | Definition |
| :---- | :---- |
| Goal 5 | Evaluate the effectiveness of the games monetization strategy |
| Question 5 | How much revenue does each paying player generate? |
| Metric 5 | ARPPU, provided by the Roblox creator dashboard. |
| Question 6 | What proportion of players become paying customers? |
| Metric 6 | Payer conversion rate (%), provided by the Roblox creator dashboard. |

# **5 \- Execution strategies**

## 

## **5.1 Target definition strategy**

The development team has agreed to define targets based on the collection of initial data, both for development goals (G01 and G02) and production goals (G03 \- G05). This means the targets for development goals will be specified after the end of the first development sprint (Sprint 1\) and the ones for production goals will be determined one week after the release of the MVP. Such decisions might help the team define realistic marks based on empiric evidence.

## **5.2 Data collection strategy**

The strategy adopted varies for each metric according to the following table

| Metric | Collection start | Measurement frequency |
| :---- | :---- | :---- |
| Metric 1 | After Sprint 3 | Every sprint |
| Metric 2 | After and during Sprint 3, respectively | Every sprint and every CI execution, respectively. |
| Metric 3 | After the first week of release | Weekly |
| Metric 4 | After the first week of release | Weekly |
| Metric 5 | One month after the first release with paid products implemented. | Monthly |
| Metric 6 | One month after the first release with paid products implemented. | Monthly |

# 6 \- Versioning

| Version | Publish Date | Title |
| -- | -- | -- |
| 1.0.0 | 2026/12/09 | Initial Version |
| 1.1.0 | 2026/12/14 | Changes in target definition strategy |
