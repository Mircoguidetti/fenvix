module xx(input signed [15:0] i, output [63:0] o); assign o=i; endmodule
module tasg(input clk, en, input [15:0] a, b, output logic [63:0] y0, output logic [63:0] e0, output logic [63:0] y1, output logic [63:0] e1, output logic [63:0] y2, output logic [63:0] e2, output logic [63:0] y3, output logic [63:0] e3, output logic [63:0] y4, output logic [63:0] e4, output logic [63:0] y5, output logic [63:0] e5, output logic [63:0] y6, output logic [63:0] e6, output logic [63:0] y7, output logic [63:0] e7, output logic [63:0] y8, output logic [63:0] e8, output logic [63:0] y9, output logic [63:0] e9, output logic [63:0] y10, output logic [63:0] e10, output logic [63:0] y11, output logic [63:0] e11, output logic [63:0] y12, output logic [63:0] e12, output logic [63:0] y13, output logic [63:0] e13, output logic [63:0] y14, output logic [63:0] e14, output logic [63:0] y15, output logic [63:0] e15, output logic [63:0] y16, output logic [63:0] e16, output logic [63:0] y17, output logic [63:0] e17, output logic [63:0] y18, output logic [63:0] e18, output logic [63:0] y19, output logic [63:0] e19, output logic [63:0] y20, output logic [63:0] e20, output logic [63:0] y21, output logic [63:0] e21, output logic [63:0] y22, output logic [63:0] e22, output logic [63:0] y23, output logic [63:0] e23, output logic [63:0] y24, output logic [63:0] e24, output logic [63:0] y25, output logic [63:0] e25, output logic [63:0] y26, output logic [63:0] e26, output logic [63:0] y27, output logic [63:0] e27, output logic [63:0] y28, output logic [63:0] e28, output logic [63:0] y29, output logic [63:0] e29, output logic [63:0] y30, output logic [63:0] e30, output logic [63:0] y31, output logic [63:0] e31, output logic [63:0] y32, output logic [63:0] e32, output logic [63:0] y33, output logic [63:0] e33, output logic [63:0] y34, output logic [63:0] e34, output logic [63:0] y35, output logic [63:0] e35, output logic [63:0] y36, output logic [63:0] e36, output logic [63:0] y37, output logic [63:0] e37, output logic [63:0] y38, output logic [63:0] e38, output logic [63:0] y39, output logic [63:0] e39, output logic [63:0] y40, output logic [63:0] e40, output logic [63:0] y41, output logic [63:0] e41, output logic [63:0] y42, output logic [63:0] e42);
logic signed [7:0] s; assign s=a[7:0]; logic [7:0] u; assign u=b[7:0]; logic signed [3:0] t; assign t=b[3:0]; logic [3:0][3:0] p; assign p=a; logic signed [3:0][3:0] ps; assign ps=a; logic signed [3:0] m[4]; assign m='{a[15:12],a[11:8],a[7:4],a[3:0]};
typedef enum logic signed [2:0] {A0=1,B0=3,C0=-2} en_t; en_t n; assign n=a[1:0]==0?A0:a[1:0]==1?B0:C0; typedef struct packed {logic signed [3:0] x; logic [2:0] y; logic signed z;} st; st r; assign r=a[7:0]; st [1:0] rr; assign rr=a; typedef logic signed [5:0] s6;
function automatic logic signed [6:0] fs(input logic signed [7:0] q); return q>>>1; endfunction function automatic s6 f6(input s6 q); return ~q; endfunction function automatic byte fb(input byte q); return q; endfunction
logic signed [1:0] ref_; assign ref_={a[0],b[0]};
assign y0=signed'({s[0],u[0]});
assign e0=ref_;
always_comb if(signed'({s[0],u[0]})<0) y1=1; else y1=0;
always_comb if(ref_<0) e1=1; else e1=0;
always_comb if(signed'({s[0],u[0]})<s) y2=1; else y2=0;
always_comb if(ref_<s) e2=1; else e2=0;
assign y3=en?signed'({s[0],u[0]}):t;
assign e3=en?ref_:t;
assign y4=en?signed'({s[0],u[0]}):u;
assign e4=en?ref_:u;
always_comb case(signed'({s[0],u[0]})) -1:y5=1; -2:y5=2; 3:y5=3; 1:y5=4; default:y5=5; endcase
always_comb case(ref_) -1:e5=1; -2:e5=2; 3:e5=3; 1:e5=4; default:e5=5; endcase
always_comb case(s) signed'({s[0],u[0]}):y6=1; default:y6=2; endcase
always_comb case(s) ref_:e6=1; default:e6=2; endcase
always_comb case(signed'({s[0],u[0]})) 8'hff:y7=1; 4'hf:y7=2; 3'h6:y7=3; default:y7=4; endcase
always_comb case(ref_) 8'hff:e7=1; 4'hf:e7=2; 3'h6:e7=3; default:e7=4; endcase
assign y8=signed'({s[0],u[0]})+s;
assign e8=ref_+s;
assign y9=signed'({s[0],u[0]})+u;
assign e9=ref_+u;
assign y10=signed'({s[0],u[0]})*s;
assign e10=ref_*s;
assign y11=signed'({s[0],u[0]})>>>1;
assign e11=ref_>>>1;
assign y12=signed'({s[0],u[0]})>>1;
assign e12=ref_>>1;
assign y13=signed'({s[0],u[0]})<<2;
assign e13=ref_<<2;
assign y14=s<<signed'({s[0],u[0]});
assign e14=s<<ref_;
assign y15={signed'({s[0],u[0]}),signed'({s[0],u[0]})};
assign e15={ref_,ref_};
assign y16={2{signed'({s[0],u[0]})}};
assign e16={2{ref_}};
assign y17=a[signed'({s[0],u[0]})];
assign e17=a[ref_];
assign y18=-signed'({s[0],u[0]});
assign e18=-ref_;
assign y19=~signed'({s[0],u[0]});
assign e19=~ref_;
assign y20=signed'({s[0],u[0]})==s;
assign e20=ref_==s;
assign y21=signed'({s[0],u[0]})==u;
assign e21=ref_==u;
function automatic logic [31:0] Gy22 (input logic signed [15:0] q); return q; endfunction assign y22=Gy22 (signed'({s[0],u[0]}));
function automatic logic [31:0] Ge22 (input logic signed [15:0] q); return q; endfunction assign e22=Ge22 (ref_);
task automatic Ty23 (input logic [15:0] q, output logic signed [15:0] r); r=q; endtask always_comb begin y23=0; Ty23 (signed'({s[0],u[0]}),y23[15:0]); end
task automatic Te23 (input logic [15:0] q, output logic signed [15:0] r); r=q; endtask always_comb begin e23=0; Te23 (ref_,e23[15:0]); end
logic signed [15:0] vy24; assign vy24=signed'({s[0],u[0]}); assign y24=vy24;
logic signed [15:0] ve24; assign ve24=ref_; assign e24=ve24;
always_comb begin y25=s; y25+=signed'({s[0],u[0]}); end
always_comb begin e25=s; e25+=ref_; end
struct packed {logic signed [15:0] q; logic [3:0] w;} vy26; assign vy26='{q:signed'({s[0],u[0]}),w:signed'({s[0],u[0]})}; assign y26=vy26;
struct packed {logic signed [15:0] q; logic [3:0] w;} ve26; assign ve26='{q:ref_,w:ref_}; assign e26=ve26;
logic signed [15:0] vy27[2]; assign vy27='{signed'({s[0],u[0]}),signed'({s[0],u[0]})}; assign y27={vy27[0],vy27[1]};
logic signed [15:0] ve27[2]; assign ve27='{ref_,ref_}; assign e27={ve27[0],ve27[1]};
always_ff @(posedge clk) y28<=signed'({s[0],u[0]});
always_ff @(posedge clk) e28<=ref_;
assign y29=20'(signed'({s[0],u[0]}));
assign e29=20'(ref_);
assign y30=2'(signed'({s[0],u[0]}));
assign e30=2'(ref_);
assign y31=signed'({s[0],u[0]}) inside {3,-1};
assign e31=ref_ inside {3,-1};
assign y32=signed'({s[0],u[0]})/3;
assign e32=ref_/3;
assign y33=signed'({s[0],u[0]})%3;
assign e33=ref_%3;
assign y34=signed'({s[0],u[0]})**2;
assign e34=ref_**2;
assign y35=signed'({s[0],u[0]})&s;
assign e35=ref_&s;
assign y36=signed'({s[0],u[0]})^16'h0;
assign e36=ref_^16'h0;
assign y37=(signed'({s[0],u[0]})>=-2)&&(signed'({s[0],u[0]})<=3);
assign e37=(ref_>=-2)&&(ref_<=3);
assign y38=^signed'({s[0],u[0]});
assign e38=^ref_;
assign y39=signed'({s[0],u[0]})?3:4;
assign e39=ref_?3:4;
assign y40=signed'({s[0],u[0]})&&en;
assign e40=ref_&&en;
xx xy41(signed'({s[0],u[0]}),y41);
xx xe41(ref_,e41);
always_comb begin y42=0; y42[b[3:0]+:8]=signed'({s[0],u[0]}); end
always_comb begin e42=0; e42[b[3:0]+:8]=ref_; end
endmodule
