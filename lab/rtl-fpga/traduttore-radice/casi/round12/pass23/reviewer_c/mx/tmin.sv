module tmin(input clk, en, input [15:0] a, b, output logic [63:0] y0, output logic [63:0] e0, output logic [63:0] y1, output logic [63:0] e1, output logic [63:0] y2, output logic [63:0] e2, output logic [63:0] y3, output logic [63:0] e3, output logic [63:0] y4, output logic [63:0] e4, output logic [63:0] y5, output logic [63:0] e5, output logic [63:0] y6, output logic [63:0] e6, output logic [63:0] y7, output logic [63:0] e7, output logic [63:0] y8, output logic [63:0] e8, output logic [63:0] y9, output logic [63:0] e9, output logic [63:0] y10, output logic [63:0] e10, output logic [63:0] y11, output logic [63:0] e11, output logic [63:0] y12, output logic [63:0] e12, output logic [63:0] y13, output logic [63:0] e13, output logic [63:0] y14, output logic [63:0] e14, output logic [63:0] y15, output logic [63:0] e15, output logic [63:0] y16, output logic [63:0] e16, output logic [63:0] y17, output logic [63:0] e17, output logic [63:0] y18, output logic [63:0] e18, output logic [63:0] y19, output logic [63:0] e19, output logic [63:0] y20, output logic [63:0] e20, output logic [63:0] y21, output logic [63:0] e21, output logic [63:0] y22, output logic [63:0] e22, output logic [63:0] y23, output logic [63:0] e23, output logic [63:0] y24, output logic [63:0] e24, output logic [63:0] y25, output logic [63:0] e25, output logic [63:0] y26, output logic [63:0] e26, output logic [63:0] y27, output logic [63:0] e27, output logic [63:0] y28, output logic [63:0] e28, output logic [63:0] y29, output logic [63:0] e29, output logic [63:0] y30, output logic [63:0] e30, output logic [63:0] y31, output logic [63:0] e31);
logic signed [7:0] s; assign s=a[7:0]; logic [7:0] u; assign u=b[7:0]; logic signed [3:0] t; assign t=b[3:0]; logic [3:0][3:0] p; assign p=a; logic [3:0] m[4]; assign m='{a[15:12],a[11:8],a[7:4],a[3:0]}; typedef enum logic [2:0] {A0=1,B0=3,C0=6} en_t; en_t n; assign n=en_t'(a[2:0]);
assign y0=(t-s>3);
assign e0=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
always_comb if((t-s>3)) y1=1; else y1=0;
always_comb if((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e1=1; else e1=0;
assign y2=(t-s>3)?5:6;
assign e2=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)?5:6;
assign y3=!(t-s>3);
assign e3=!(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
assign y4=en&&(t-s>3);
assign e4=en&&(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
assign y5=(t-s>3)||en;
assign e5=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)||en;
assign y6=en&(t-s>3);
assign e6=en&(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
assign y7={(t-s>3)};
assign e7={(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)};
assign y8={3{(t-s>3)}};
assign e8={3{(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)}};
always_comb case((t-s>3)) 1'b1:y9=7; default:y9=8; endcase
always_comb case((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) 1'b1:e9=7; default:e9=8; endcase
always_comb case(1'b1) (t-s>3):y10=7; default:y10=8; endcase
always_comb case(1'b1) (($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3):e10=7; default:e10=8; endcase
assign y11=a[(t-s>3)];
assign e11=a[(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)];
always_ff @(posedge clk) if((t-s>3)) y12<=a; else y12<=b;
always_ff @(posedge clk) if((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e12<=a; else e12<=b;
assign y13=(t-s>3)+b;
assign e13=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)+b;
assign y14=(t-s>3)==en;
assign e14=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)==en;
always_comb begin automatic int k=0; while((t-s>3)&&k<3) k++; y15=k; end
always_comb begin automatic int k=0; while((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)&&k<3) k++; e15=k; end
always_comb begin y16=0; for(int k=0;k<3&&(t-s>3);k++) y16=y16+1; end
always_comb begin e16=0; for(int k=0;k<3&&(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);k++) e16=e16+1; end
always_comb if(en) y17=1; else if((t-s>3)) y17=2; else y17=3;
always_comb if(en) e17=1; else if((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e17=2; else e17=3;
assign y18=|(t-s>3);
assign e18=|(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
assign y19=8'((t-s>3));
assign e19=8'((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3));
assign y20=(t-s>3) inside {1};
assign e20=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3) inside {1};
assign y21=a>>(t-s>3);
assign e21=a>>(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3);
always_latch if((t-s>3)) y22=b;
always_latch if((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e22=b;
wire wy23=(t-s>3); always_ff @(posedge wy23) y23<=b;
wire we23=(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3); always_ff @(posedge we23) e23<=b;
always_ff @(posedge clk iff (t-s>3)) y24<=b;
always_ff @(posedge clk iff (($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e24<=b;
task automatic Ty25 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Ty25 ((t-s>3),y25);
task automatic Te25 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Te25 ((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3),e25);
function automatic logic [7:0] Gy26 (input logic q); return q?9:4; endfunction assign y26=Gy26 ((t-s>3));
function automatic logic [7:0] Ge26 (input logic q); return q?9:4; endfunction assign e26=Ge26 ((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3));
function automatic logic Ry27 (input logic [15:0] a,b); return (t-s>3); endfunction assign y27=Ry27 (a,b);
function automatic logic Re27 (input logic [15:0] a,b); return (($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3); endfunction assign e27=Re27 (a,b);
always_comb begin y28=0; repeat((t-s>3)) y28=y28+1; end
always_comb begin e28=0; repeat((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e28=e28+1; end
struct packed {logic [2:0] g; logic h;} vy29; assign vy29='{g:2,h:(t-s>3)}; assign y29=vy29;
struct packed {logic [2:0] g; logic h;} ve29; assign ve29='{g:2,h:(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)}; assign e29=ve29;
always_comb unique if((t-s>3)) y30=1; else y30=0;
always_comb unique if((($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)) e30=1; else e30=0;
assign y31=en?a:(t-s>3)?b:7;
assign e31=en?a:(($signed({{12{b[3]}},b[3:0]})-$signed({{8{a[7]}},a[7:0]}))>16'sd3)?b:7;
endmodule
