* GAMS model: Multi-period optimal infrastructure planning of natural gas pipeline network
* Translated from: Wen et al. (2022) "Multi-period optimal infrastructure planning..."

* define all types of indices and sets
Sets
    i        "All nodes (Na)" /n1*n14/
    Ns(i)    "Gas source nodes" /n1*n3/
    Nd(i)    "Demand nodes" /n9*n14/
    Nq(i)    "Storage nodes" /n7,n8/
    Nn(i)    "Ordinary nodes (not Ns, Nd, Nq)" /n4*n6/
;
Alias (i,j);

Sets
    Ea(i,j)  "All possible pipeline routes"   
    Es(i,j)  "Unidirectional pipelines subset of Ea"  
    Ed(i,j)  "Bidirectional pipelines subset of Ea" 
    Ep(i,j)  "Existing pipelines subset of Ea" 
    Ee(i,j)  "Alternative (expandable) pipelines subset of Ea"
    En(i,j)  "New pipeline candidate routes subset of Ea"
*/ n2.n12, n2.n7, n2.n13, n2.n9 /
    
    t   "time periods (t = 0..T)" / t1*t7 /
    d   "pipeline diameter specification, D is the set" / DN813,DN610,DN400,DN200 /

;
* tp is used when previous time period is called
Alias(t,tp) ;

* All possible pipelines (Ea)
Table all_paths(i,j)    "all possible pathways for pipelines"
           n4  n5  n6  n7  n8  n9  n10 n11 n12 n13 n14
n1         0   0   0   1   0   0   0   0   0   0   1
n2         0   0   1   1   0   1   0   0   1   1   0
n3         1   0   0   0   1   0   0   0   0   0   0
n4         0   0   0   0   0   0   1   0   0   0   0
n5         0   0   0   0   0   0   0   1   0   0   0
n6         0   0   0   1   0   0   0   0   0   0   1
n7         0   0   0   0   0   1   0   0   0   1   0
n8         0   0   0   0   0   1   0   0   0   0   0
n9         0   0   0   0   0   0   0   0   1   0   0
n10        0   1   0   0   0   0   0   0   0   0   0
n11        0   0   0   0   0   0   0   0   0   0   0
n12        0   0   0   0   0   0   0   1   0   0   0
n13        0   0   0   0   0   0   0   0   1   0   0
n14        0   0   0   0   0   0   0   0   0   0   0 ;

$ontext
Table all_paths(i,j)    "all possible pathways for pipelines, including bidirectional"
           n4  n5  n6  n7  n8  n9  n10 n11 n12 n13 n14
n1         1   0   1   1   1   1   0   0   0   0   1
n2         0   0   1   1   0   1   0   1   1   1   0
n3         1   1   1   1   1   0   0   0   0   0   0
n4         0   0   0   0   0   0   1   0   0   0   0
n5         0   0   0   0   1   1   0   1   1   0   0
n6         0   0   0   1   0   1   0   0   1   1   1
n7         0   1   1   0   0   1   0   0   0   1   0
n8         0   1   0   0   0   1   1   1   0   0   0
n9         0   1   0   1   1   0   1   1   1   0   0
n10        0   1   0   0   0   0   0   0   0   0   0
n11        0   0   0   0   0   0   0   0   0   0   0 
n12        0   0   0   0   0   0   0   1   0   0   0
n13        0   0   0   0   1   1   0   1   1   0   0
n14        0   0   1   0   0   0   0   0   0   0   0 ;
$offtext
Ea(i,j) = yes$ (all_paths(i,j) = 1);
Es(i,j) = yes$ (all_paths(i,j) = 1 and all_paths(j,i) = 0);
Ed(i,j) = yes$ (all_paths(i,j) = 1 and all_paths(j,i) = 1);


* Existing topology
Table existing_paths(i,j) "Existing pipelines subset of Ea"
           n4  n5  n6  n7  n8  n9  n10 n11 n12 n13 n14
n1         0   0   0   1   0   0   0   0   0   0   1
n2         0   0   1   0   0   0   0   0   0   0   0
n3         1   0   0   0   1   0   0   0   0   0   0
n4         0   0   0   0   0   0   1   0   0   0   0
n5         0   0   0   0   0   0   0   1   0   0   0
n6         0   0   0   1   0   0   0   0   0   0   1
n7         0   0   0   0   0   1   0   0   0   1   0
n8         0   0   0   0   0   1   0   0   0   0   0
n9         0   0   0   0   0   0   0   0   1   0   0
n10        0   1   0   0   0   0   0   0   0   0   0
n11        0   0   0   0   0   0   0   0   0   0   0
n12        0   0   0   0   0   0   0   1   0   0   0
n13        0   0   0   0   0   0   0   0   1   0   0
n14        0   0   0   0   0   0   0   0   0   0   0 ;
Ep(i,j) = yes$ (existing_paths(i,j) = 1) ;

* ppssible new construction paths are the pipelines not exsit yet
En(i,j) = yes$ (all_paths(i,j) = 1 and existing_paths(i,j) = 0) ;

* Expandable paths
Table expandable_paths(i,j) "Expandable pipelines subset of Ep"
           n4  n5  n6  n7  n8  n9  n10 n11 n12 n13 n14
n1         0   0   0   0   0   0   0   0   0   0   0
n2         0   0   0   0   0   0   0   0   0   0   0
n3         0   0   0   0   0   0   0   0   0   0   0
n4         0   0   0   0   0   0   0   0   0   0   0
n5         0   0   0   0   0   0   0   0   0   0   0
n6         0   0   0   1   0   0   0   0   0   0   0
n7         0   0   0   0   0   1   0   0   0   1   0
n8         0   0   0   0   0   0   0   0   0   0   0
n9         0   0   0   0   0   0   0   0   1   0   0
n10        0   0   0   0   0   0   0   0   0   0   0
n11        0   0   0   0   0   0   0   0   0   0   0
n12        0   0   0   0   0   0   0   0   0   0   0
n13        0   0   0   0   0   0   0   0   0   0   0
n14        0   0   0   0   0   0   0   0   0   0   0 ;
Ee(i,j) = yes$ (expandable_paths(i,j)) ;




Parameters
* Supply & demand
    q_dem(i,t)      "gas demand at node i during period t, 1e8m^3, zero if not demand node"
    q_sup(i,t)      "gas supply at node during period t, 1e8m^3, zero if not spurce node "
    
* Pipeline parameters
    b_start(i,j)      "Whether the pipeline exisits between nodes i and j at  initial state"
    l(i,j)      "distance between nodes i and j, km"
    p_tran(i,j,t)   "transportation cost between nodes i and j during period t, $/1e3m^3-km"
    r_disc           "discount rate" /0.08/
    lead        "lead time of pipeline constanction, half-year"
    beta_capacity   "use proportion of transmission capacity" /0.8/
    M           "big M" /1e6/
    c_type(d)         "construction cost per unit length of type d pipeline 1e4$/km"
    a_start(i,j)      "pipeline transmission capacity between nodes i and j at iniital state 1e8m^3"
    a_type(d)   "pipeline transmission capacity for type d"

* Storage parameters
    c_inj(i)    "unit gas injection cost of node i, M$/1e8m^3"
    c_ext(i)    "unit gas extraction cost of node i, M$/1e8m^3"
    c_sto(i)    "unit gas storage cost of node i, M$/1e8m^3"
    s_min(i)    "minimum injection capacity of gas storage, 1e8m^3"
    s_max(i)    "maximum injection capacity of gas storage, 1e8m^3"
    v_min(i)    "minimum storage capacity at node i, 1e8m^3"
    v_max(i)    "maximum storage capacity at node i, 1e8m^3"
    v_start(i)  "initial gas storage at node i, 1e8m^3"
    u_min(i)    "minimum extraction from storgae at node i, 1e8m^3"
    u_max(i)    "maximum extraction from storgae at node i, 1e8m^3"
    
    k(i)        "gas leakage rate at storage at node i"
    k_ext(i)    "gas leakage rate at extraction from storage at node i"
    k_inj(i)    "gas leakage rate at injection to storage at node i"
;

lead = 1 ;

p_tran(i,j,t)$Ea(i,j) = 0.1 ;

b_start(i,j)$Ea(i,j) = 0;            
b_start(i,j)$Ep(i,j) = 1;

Table initial_capacity_data(i,j) "Initial transmission capacity, 1e8 m3"
               n4     n5     n6     n7     n8    n9     n10     n11     n12     n13     n14
n1                                  40                                                  40
n2                           40                   
n3             30                          30
n4                                                      30
n5                                                              30
n6                                  40                                                  40
n7                                               30                             30
n8                                               30
n9                                                                      22
n10                   30
n11
n12                                                             30
n13                                                                     22
n14                                                                                               ;
a_start(i,j)$Ea(i,j) = initial_capacity_data(i,j) ;
*a_start(i,j) = 0$(not Ep(i,j)) ;

* -- Supply Data --
Table q_sup_table(i,t) "Gas supply, 1e8 m3"
        t1   t2    t3    t4    t5    t6    t7
n1      20   22    24.2  26.6  29.3  32.2  35.4
n2      20   22    24.2  26.6  29.3  32.2  35.4
n3      20   22    24.2  26.6  29.3  32.2  35.4 ;
*q_sup(i,t) = 0 ;
*q_sup(i,t)$(Ns(i)) = q_sup_table(i,t);
q_sup(i,t) = q_sup_table(i,t);

* -- Demand Data --
Table q_dem_table(i,t) "Gas demand at node i during period t, 1e8 m3"
        t1    t2    t3    t4    t5    t6    t7
n9      18    20.3  23.0  26.0  29.3  33.2  37.5
n10     9     10.2  11.5  13.0  14.7  16.6  18.7
n11     9     10.2  11.5  13.0  14.7  16.6  18.7
n12     9     10.2  11.5  13.0  14.7  16.6  18.7
n13     4.5   5.1   5.7   6.5   7.3   8.3   9.4
n14     4.5   5.1   5.7   6.5   7.3   8.3   9.4  ;
q_dem(i,t)$(Nd(i)) = q_dem_table(i,t);


* -- Pipeline Data --
* Length, km
Table length_data(i,j) "Pipeline lengths between nodes, km"
           n4   n5   n6   n7   n8   n9   n10  n11  n12  n13  n14
n1         20    0   35   30   28   32    0    0    0    0   30
n2          0    0   40   50    0   50    0   45   50   50    0
n3         20   22   25   28   20    0    0    0    0    0    0
n4          0    0    0    0    0    0   20    0    0    0    0
n5          0    0    0    0   18   22    0   20   25    0    0
n6          0    0    0   28    0   30    0    0   25   28   30
n7          0   30   28    0    0   30    0    0    0   20    0
n8          0   25    0    0    0   20   22   22    0    0    0
n9          0   28    0   30   20    0   25   28   20    0    0
n10         0   22    0    0    0    0    0    0    0    0    0
n11         0    0    0    0    0    0    0    0    0    0    0
n12         0    0    0    0    0    0    0   20    0    0    0
n13         0    0    0    0   20   25    0   22   28    0    0
n14         0    0   30    0    0    0    0    0    0    0    0 ;
l(i,j)$Ea(i,j) = length_data(i,j) ;


* Pipe types
Table PipeTypeData(d,*)
            cost   capacity
DN813       900    27
DN610       650    18
DN400       500    11
DN200       200    4   ;
c_type(d) = PipeTypeData(d,'cost');
a_type(d) = PipeTypeData(d,'capacity');


* Optional: all other l(i,j) zero
*l(i,j) = 0$(not l(i,j));


* -- Storage Data --
Table StorageData(i,*)
               c_inj  c_ext  c_sto  s_min  s_max  v_min  v_max  v_start  u_min  u_max  k     k_ext  k_inj
n7             1      1      1      0      8      0      4      0.0001   0      8     0.0001 0.001  0.001
n8             1      1      1      0      8      0      4      0.0001   0      8     0.0001 0.001  0.001  ;
* Assign storage parameters from table
c_inj(i)   = StorageData(i,'c_inj');
c_ext(i)   = StorageData(i,'c_ext');
c_sto(i)   = StorageData(i,'c_sto');
s_min(i)   = StorageData(i,'s_min');
s_max(i)   = StorageData(i,'s_max');
v_min(i)   = StorageData(i,'v_min');
v_max(i)   = StorageData(i,'v_max');
v_start(i) = StorageData(i,'v_start');
u_min(i)   = StorageData(i,'u_min');
u_max(i)   = StorageData(i,'u_max');
k(i)       = StorageData(i,'k');
k_ext(i)   = StorageData(i,'k_ext');
k_inj(i)   = StorageData(i,'k_inj');




Variables
    C_total      "present value of total cost during the decision cycle, M$"
    C(t)        "cash flow during period t, $"
    
    Cost_inj(t)    "cost of gas injection task to storage during period t, M$"
    Cost_ext(t)    "cost of gas extraction task from storage during period t, M$"
    Cost_pipe(t)   "construction cost of new or expanded pipelines during period t, M$"
    Cost_sto(t)    "cost of storage task during period t, M$"
    Cost_stor(t)   "total cost of storage-related tasks during period t, M$"
    
    Cost_tran(t)   "transmission cost of qualified gas during period t, M$"
    A(i,j,t)    "pipeline transmission capacity from node i to node j during period t, 1e8m^3"
    A_add(i,j,t)    "added pipeline transmission capacity from node i to node j during peirod t, 1e8m^3"
    
    V(i,t)      "gas storage volume of node i during period t, 1e8m^3"
    Q_pipe(i,j,t)   "pipeline flowrate from node i to node j during period t, 1e8m^3"
    Q_do(i,t)   "download flowrate of node i during period t, 1e8m^3"
    Q_up(i,t)   "upload flowrate of node i during period t, 1e8m^3"
    R_uti(i,j,t)    "utilization rate of pipeline between node i and node j during period t"
;
* initialize (ensure non-supply nodes have no supply and non-demand nodes have no demand)
V.l(i,t) = v_start(i) ;
A.l(i,j,t)$(not(Ep(i,j)) and ord(t)=1) = 0 ;
A.lo(i,j,t) = 0 ;
A.up(i,j,t) = 100 ;

Positive Variables
    C(t)      
    
    Cost_inj(t)
    Cost_ext(t)    
    Cost_pipe(t)   
    Cost_sto(t)    
    Cost_stor(t)   
    
    Cost_tran(t)   

    A_add(i,j,t)   

    Q_pipe(i,j,t)  
    Q_do(i,t)  
    Q_up(i,t)   
;

* Decision varibales
Binary Variables
    B(i,j,t,d)  "one if a type d pipelines is built or expanded between nodes i and j during periodt, zero otherwise"
    E(i,j,t)    "one if there is a pipeline between nodes i and j during period t, zero otherwise"
    P(i,j,t)    "one if gas's direction flows from node i to node j during period t, zero otherwise"
;

$ontext
* --- Deactivate pathways not possible --
Equations deactivate_nonEa_flow(i,j,t)    "force zero flow on non-possible paths"
          deactivate_nonEa_dir(i,j,t)     "force zero direction on non-possible paths"
          deactivate_nonEa_capacity(i,j,t) "force zero capacity on non-possible paths" ;

deactivate_nonEa_flow(i,j,t)$(not Ea(i,j)).. Q_pipe(i,j,t) =e= 0 ;
deactivate_nonEa_dir(i,j,t)$(not Ea(i,j)).. P(i,j,t) =e= 0 ;
deactivate_nonEa_capacity(i,j,t)$(not Ea(i,j)).. A(i,j,t) =e= 0 ;
$offtext

* --- Objective Function ---
* (1)
Equations obj   "objective function, minimize total cost";
obj.. C_total =e=  sum(t, C(t) / ((1+r_disc)**ord(t))) ;

* (2)
Equations cash_flow(t)     "cash flow in each time period" ;
cash_flow(t).. C(t) =e= Cost_tran(t) + Cost_pipe(t) + Cost_stor(t) ;

* (3)
Equations Cost_tran_def(t)  "definition for transmission cost";
Cost_tran_def(t).. Cost_tran(t) =e= sum((i,j), p_tran(i,j,t) * Q_pipe(i,j,t) * l(i,j)) ;

* (4)
Equations Cost_pipe_def(t)  "construction cost of a new or expanded pipeline in each time period";
Cost_pipe_def(t).. Cost_pipe(t) =e= sum((i,j,d), c_type(d) * l(i,j) * B(i,j,t,d)) ;

* (5)
Equations Cost_stor_def(t)     "definition for storage cost during each time period" ;
Cost_stor_def(t).. Cost_stor(t) =e= Cost_inj(t) + Cost_ext(t) + Cost_sto(t) ;

* (6)
Equations
*          Q_do_lim(i,t)         "definition of downloading from network into storage at node i in period t"
          Cost_inj_def(t)       "definition of cost of gas injection task in each time period" ;
*Q_do_lim(i,t)$(Nq(i)).. Q_do(i,t) =l= (1-k_inj(i)) * sum(j, Q_pipe(j,i,t)) ; 
Cost_inj_def(t).. Cost_inj(t) =e= sum(i$Nq(i), Q_do(i,t) * c_inj(i)) ;
*Cost_inj_def(t).. Cost_inj(t) =e= sum(i$Nq(i), sum(j, Q_pipe(j,i,t)) * c_inj(i)) ;

* (7)
Equations Cost_sto_def(t,tp)       "definition of cost of storage task in each time period" ;
Cost_sto_def(t,tp)$(ord(tp)=ord(t)-1).. Cost_sto(t) =e=sum(i$Nq(i), 0.5 * (v_start(i) + V(i,t)) * c_sto(i)$(ord(t)=1)
                                                                  + 0.5 * (V(i,tp) + V(i,t)) * c_sto(i)$(ord(t)>1) );
* sum(i$Nq(i), 0.5 * (V(i,tp) + V(i,t)) * c_sto(i) );                                    

* (8)                                    
Equations
*          Q_up_lim(i,t)         "limit of uploading to network from storage extraction at node i in period t"
          Cost_ext_def(t)       "definition of cost of gas extraction tast in each time period" ;
*Q_up_lim(i,t)$(Nq(i)).. Q_up(i,t) =l= Q_do(i,t) + V(i,t) ;
*Cost_ext_def(t).. Cost_ext(t) =e= sum(i$Nq(i), (1/(1 - k_ext(i))) * sum(j, Q_pipe(j,i,t)) * c_ext(i)) ;
*Cost_ext_def(t).. Cost_ext(t) =e= sum(i$Nq(i), Q_up(i,t) * c_ext(i)) ;
Cost_ext_def(t).. Cost_ext(t) =e= sum(i$Nq(i), (1/(1 - k_ext(i))) * sum(j, Q_up(i,t)) * c_ext(i)) ;


* --- Node Flowrate Balance Constraints ---
* (9)
Equations
*flow_conserv_storage(i,t)    "balance at storage" 
          flow_conserv(i,t)            "balance at all nodes" ;
*flow_conserv_storage(i,t)$(Nq(i)).. Q_do(i,t) + V(i,t) =e= Q_up(i,t) ;
flow_conserv(i,t).. Q_up(i,t) + sum(j, Q_pipe(j,i,t)) =e= sum(j, Q_pipe(i,j,t)) + Q_do(i,t) ;

* (10)
Equations source_node_constr(i,t)   "upload flowrate is less than or equal to local production capacity" ;
source_node_constr(i,t)$(Ns(i)).. Q_up(i,t) =l= q_sup(i,t) ;
*source_node_constr(i,t)$Ns(i).. Q_up(i,t) =l= q_sup(i,t) ;

* (11)
Equations demand_node_constr(i,t)    "download flowrate is greater or equation to local demand" ;
demand_node_constr(i,t)$Nd(i).. Q_do(i,t) =g= q_dem(i,t) ;

* (12)
Equations other_node_constr(i,t)    "no download flowrates at other nodes" ;
other_node_constr(i,t)$(not (Nd(i) or Nq(i))).. Q_do(i,t) =e= 0 ;
Equations other_node_constr_up(i,t) "no upload flowrates at other nodes" ;
other_node_constr_up(i,t)$(not (Ns(i) or Nq(i))).. Q_up(i,t) =e= 0 ;

* (13)
Equations pipeflow_no_self(i,j,t)  "pipeline flowrate only exist between different nodes" ;
pipeflow_no_self(i,j,t)$(sameas(i,j)).. Q_pipe(i,j,t) =e= 0 ;

* --- Pipeline Network Structural Constraints ---
* (14)
Equations topology_start(i,j,t)         "Does a pipeline exist between nodes i and j at initial state?" ;
*topology_start(i,j,t).. E(i,j,'t1') =e= b_start(i,j) ;
topology_start(i,j,t)$(Ea(i,j) and ord(t)=1).. E(i,j,t) =e= b_start(i,j) ;

* (15)(16)
Equations pipe_construction(i,j)    "Only one construction between two nodes"  
          Pipe_construction_notallow(i,j)   "No construction allowed if already exist" ;
pipe_construction(i,j)$(Ea(i,j) and (Ee(i,j) or En(i,j))).. sum((t,d), B(i,j,t,d)) =l= 1 ;
pipe_construction_notallow(i,j)$(Ea(i,j) and (not (Ee(i,j) or En(i,j)))).. sum((t,d), B(i,j,t,d)) =e= 0 ;

* (17)
Equations after_construction(i,j,t,tp)    "pipeline exist after construction lead time" ;
after_construction(i,j,t,tp)$(Ea(i,j) and ((ord(tp) + lead) = ord(t)) and (Ee(i,j) or En(i,j))).. sum(d, B(i,j,tp,d)) =l= E(i,j,t) ;

* (18)
Equations pipe_exist(i,j,t)          "pipeline may be already exsiting or constructed" ;
pipe_exist(i,j,t)$(Ea(i,j)).. E(i,j,t) =l= sum((tp,d), B(i,j,tp,d)) + b_start(i,j) ;

* (19)
Equations subsequent_use(i,j,t,tp)        "exisitng pipeline can be used in subsequence period" ;
subsequent_use(i,j,t,tp)$(Ea(i,j) and (ord(tp) + 1 = ord(t))).. E(i,j,tp) =l= E(i,j,t) ;

* --- Pipeline Transmision Capacity Constraints ---
* (20)
*A.l(i,j,t)$(not(Ep(i,j))) = 0 ;
A.l(i,j,t)$(Ea(i,j) and ord(t)=1) = a_start(i,j) ;
Equations notexpandable_capacity(i,j,t)         "built pipeline capacity with no expansion" ;
notexpandable_capacity(i,j,t)$((Ea(i,j)) and not(Ee(i,j) or En(i,j)) and ord(t)>1).. A(i,j,t) =e= a_start(i,j) ;
*built_notexpandable_capacity(i,j,t)$(Ep(i,j) and (not (Ee(i,j) or En(i,j)))).. A(i,j,t) =e= a_start(i,j) ;

* replace (21)-(24)
Equations add_capacity(i,j,t,tp)       "capacity to add based on type" ;
add_capacity(i,j,t,tp)$((Ee(i,j) or En(i,j)) and (ord(tp)=ord(t)+lead) and (ord(t)>1) ).. A_add(i,j,tp) =e= sum(d, a_type(d) * B(i,j,t,d)) ;

Equations expandable_capacity(i,j,t,tp)         "built pipeline capacity with potential expansion" ;
expandable_capacity(i,j,t,tp)$((En(i,j) or En(i,j)) and (ord(tp)=ord(t)-1) and (ord(t)>1)).. A(i,j,t) =e= A(i,j,tp) + A_add(i,j,t);
*A.l(i,j,t)$(Ee(i,j)) = a_start(i,j) ;
*A.l(i,j,t)$(En(i,j)) = 0 ;
*Equations built_expandable_capacity(i,j,t,tp, tc)      "built pipeline capacity with possible expansion" ;
*built_expandable_capacity(i,j,t,tp, tc)$((Ee(i,j) or En(i,j)) and (ord(tp) = ord(t) - 1) and (ord(tc) = ord(t) - lead))..
*                    A(i,j,t) =e= A(i,j,tp) + sum(d, a_type(d) * B(i,j,tc,d)) ;
$ontext
Equations add_capacity(i,j,t)       "capacity to add based on type" ;
add_capacity(i,j,t).. A_add(i,j,t) =e= sum((tp,d), a_type(d) * B(i,j,tp,d)) ; 

Equations built_expandable_capacity(i,j,t,tp)      "built pipeline capacity with possible expansion" ;
built_expandable_capacity(i,j,t)$(Ee(i,j)).. A(i,j,t) =e= a_start(i,j) + A_add(i,j,t) * E(i,j,t) ;

Equations new_construct_capacity(i,j,t)         "not yet built and possible for new constructed capacity" ;
new_construct_capacity(i,j,t)$(En(i,j)).. A(i,j,t) =e= 0 + A_add(i,j,t) * E(i,j,t) ;
$offtext


* (25)
Equations capacity_reserved(i,j,t)      "reserve a certain portion of capacity for safety" ;
capacity_reserved(i,j,t)$Ea(i,j).. Q_pipe(i,j,t) =l= beta_capacity * A(i,j,t) ;
*capacity_reserved(i,j,t).. Q_pipe(i,j,t) =e= beta_capacity * A(i,j,t) ;

* --- Pipe Flow Direction Constraints ---
* (26)
Equations direction_possible(i,j,t)     "flow direction is only possible if pipeline exists" ;
direction_possible(i,j,t)$Ea(i,j).. P(i,j,t) =l= E(i,j,t) ;

* (27)(28)
Equations unidirection(i,j,t)           "unidirectional pipeline flwo direction is fixed (if exsit)"
          unidirection_other(j,i,t)     "other direction is zero" ;
unidirection(i,j,t)$(ord(t)=1 and Es(i,j)*Ep(i,j)).. P(i,j,t) =e= 1 ;
unidirection_other(j,i,t)$(Es(i,j)).. P(j,i,t) =e= 0 ;

*(29)
Equations one_direction(i,j,t)      "only one flow direction in the pipeline at the same time" ;
one_direction(i,j,t)$Ea(i,j).. P(i,j,t) + P(j,i,t) =l= 1 ;

* (30)
Equations direction_consistency(i,j,t)  "(big M) flowrate and flow direction need to be consistent" ;
direction_consistency(i,j,t)$Ea(i,j).. Q_pipe(i,j,t) =l= M * P(i,j,t) ;


*--- Gas Storage Constraints ---
* (31)
Equations storage_start(i,t)        "initial state of storage with leakages from 3 processes" ;
*linear
storage_start(i,t)$(Nq(i) and (ord(t) = 1)).. V(i,t) * (1 + 0.5*(1-k(i))) =e= v_start(i) + Q_do(i,t) * (1-k_inj(i)) - Q_up(i,t) / (1-k_ext(i)) - 0.5 * v_start(i) * (1-k(i)) ;
*nonlinear
*storage_start(i,t)$(Nq(i) and (ord(t) = 1)).. V(i,t) =e= v_start(i) + Q_do(i,t) * (1-k_inj(i)) - Q_up(i,t) / (1-k_ext(i)) - 0.5 * (v_start(i) + V(i,t)) * (1-k(i)) ;
*storage_start(i,t)$(Nq(i) and (ord(t)=1)).. V(i,t) =e= v_start(i) ;
*storage_start(i,t)$(ord(t)=1).. V(i,t) =e= v_start(i) + Q_do(i,t) * (1-k_inj(i)) + Q_up(i,t) / (1-k_ext(i)) - 0.5 * (v_start(i) + V(i,t)) * (1-k(i)) ;

* (32)
Equations storage_def(i,t,tp)        "initial state of storage with leakages from 3 processes" ;
*linear
storage_def(i,t,tp)$(Nq(i) and (ord(t)>1) and (ord(tp) = ord(t)-1)).. V(i,t) * (1 + 0.5*(1-k(i))) =e= V(i,tp) + Q_do(i,t) * (1-k_inj(i)) - Q_up(i,t) / (1-k_ext(i)) - 0.5 * V(i,tp) * (1-k(i)) ;
*nonlinear
*storage_def(i,t,tp)$(Nq(i) and (ord(t)>1) and (ord(tp) = ord(t)-1)).. V(i,t) =e= V(i,tp) + Q_do(i,t) * (1-k_inj(i)) - Q_up(i,t) / (1-k_ext(i)) - 0.5 * (v_start(i) + V(i,t)) * (1-k(i)) ;
*storage_def(i,t,tp)$(Nq(i) and (ord(tp) = ord(t)-1)).. V(i,t) =e= V(i,tp) + Q_do(i,t) * (1-k_inj(i)) + Q_up(i,t) / (1-k_ext(i)) - 0.5 * (v_start(i) + V(i,t)) * (1-k(i)) ;

* (33) storage limits
V.lo(i,t)$(not(Nq(i))) = 0 ;
V.up(i,t)$(not(Nq(i))) = 0.0001 ;
V.lo(i,t)$Nq(i) = V_min(i) ;
V.up(i,t)$Nq(i) = V_max(i) ;

* (34) injection limits
Q_do.lo(i,t)$Nq(i) = s_min(i) ;
Q_do.up(i,t)$Nq(i) = s_max(i) ;

* (35) extraction limits
Q_up.lo(i,t)$Nq(i) = u_min(i) ;
Q_up.up(i,t)$Nq(i) = u_max(i) ;

$ontext
* (33)
Equations storage_lower(i,t)        "lower limit of storage capacity"
          storage_upper(i,t)        "upper limit of storage capacity" ;
storage_lower(i,t)$(Nq(i)).. V(i,t) =g= V_min(i) ;
storage_upper(i,t)$(Nq(i)).. V(i,t) =l= V_max(i) ;

* (34)
Equations download_lower(i,t)      "lower limit of gas download"
          download_upper(i,t)      "upper limit of gas download" ;
download_lower(i,t)$(Nq(i)).. Q_do(i,t) =g= s_min(i) ;
download_upper(i,t)$(Nq(i)).. Q_do(i,t) =l= s_max(i) ;

* (35)
Equations upload_lower(i,t)         "lower limit of gas upload"
          upload_upper(i,t)         "upper limut of gas download" ;
upload_lower(i,t)$(Nq(i)).. Q_up(i,t) =g= u_min(i) ;
upload_upper(i,t)$(Nq(i)).. Q_up(i,t) =l= u_max(i) ;
$offtext

* (36)(37)
Equations extract_limit_start(i,t)  "initial gas extraction should be less than inventory"
          extract_limit(i,t,tp)        "gas extracton should be less than inventory" ;
extract_limit_start(i,t)$(Nq(i) and ord(t)=1).. Q_up(i,t) =l= v_start(i) ;
extract_limit(i,t,tp)$((Nq(i)) and (ord(t)>1) and (ord(tp)=ord(t)-1)).. Q_up(i,t) =l= V(i,tp) ;

model plan7yrs /all/ ;
option minlp = baron ;
option mip = cplex ;
solve plan7yrs using mip minimizing C_total ;
 
Display
* sets
q_sup, q_dem, b_start, Ea, Es, Ed, Ep, Ee, En,
* costs
C_total.l, C.l, Cost_tran.l, Cost_pipe.l, Cost_stor.l,
* pipelines
B.l, E.l, P.l, A.l, Q_pipe.l, a_start, b_start, l,
* nodes
Q_up.l, Q_do.l,
* storage
V.l, Cost_inj.l, Cost_sto.l, Cost_ext.l, v_start
;
