module tinsu(input clk, en, input [15:0] a, b, output logic [63:0] y0, output logic [63:0] e0, output logic [63:0] y1, output logic [63:0] e1, output logic [63:0] y2, output logic [63:0] e2, output logic [63:0] y3, output logic [63:0] e3, output logic [63:0] y4, output logic [63:0] e4, output logic [63:0] y5, output logic [63:0] e5, output logic [63:0] y6, output logic [63:0] e6, output logic [63:0] y7, output logic [63:0] e7, output logic [63:0] y8, output logic [63:0] e8, output logic [63:0] y9, output logic [63:0] e9, output logic [63:0] y10, output logic [63:0] e10, output logic [63:0] y11, output logic [63:0] e11, output logic [63:0] y12, output logic [63:0] e12, output logic [63:0] y13, output logic [63:0] e13, output logic [63:0] y14, output logic [63:0] e14, output logic [63:0] y15, output logic [63:0] e15, output logic [63:0] y16, output logic [63:0] e16, output logic [63:0] y17, output logic [63:0] e17, output logic [63:0] y18, output logic [63:0] e18, output logic [63:0] y19, output logic [63:0] e19, output logic [63:0] y20, output logic [63:0] e20, output logic [63:0] y21, output logic [63:0] e21, output logic [63:0] y22, output logic [63:0] e22, output logic [63:0] y23, output logic [63:0] e23, output logic [63:0] y24, output logic [63:0] e24, output logic [63:0] y25, output logic [63:0] e25, output logic [63:0] y26, output logic [63:0] e26, output logic [63:0] y27, output logic [63:0] e27, output logic [63:0] y28, output logic [63:0] e28, output logic [63:0] y29, output logic [63:0] e29, output logic [63:0] y30, output logic [63:0] e30, output logic [63:0] y31, output logic [63:0] e31);
logic signed [7:0] s; assign s=a[7:0]; logic [7:0] u; assign u=b[7:0]; logic signed [3:0] t; assign t=b[3:0]; logic [3:0][3:0] p; assign p=a; logic [3:0] m[4]; assign m='{a[15:12],a[11:8],a[7:4],a[3:0]}; typedef enum logic [2:0] {A0=1,B0=3,C0=6} en_t; en_t n; assign n=en_t'(a[2:0]);
assign y0=(u inside {[3:200],8'd255});
assign e0=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
always_comb if((u inside {[3:200],8'd255})) y1=1; else y1=0;
always_comb if(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e1=1; else e1=0;
assign y2=(u inside {[3:200],8'd255})?5:6;
assign e2=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)?5:6;
assign y3=!(u inside {[3:200],8'd255});
assign e3=!((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
assign y4=en&&(u inside {[3:200],8'd255});
assign e4=en&&((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
assign y5=(u inside {[3:200],8'd255})||en;
assign e5=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)||en;
assign y6=en&(u inside {[3:200],8'd255});
assign e6=en&((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
assign y7={(u inside {[3:200],8'd255})};
assign e7={((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)};
assign y8={3{(u inside {[3:200],8'd255})}};
assign e8={3{((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)}};
always_comb case((u inside {[3:200],8'd255})) 1'b1:y9=7; default:y9=8; endcase
always_comb case(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) 1'b1:e9=7; default:e9=8; endcase
always_comb case(1'b1) (u inside {[3:200],8'd255}):y10=7; default:y10=8; endcase
always_comb case(1'b1) ((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255):e10=7; default:e10=8; endcase
assign y11=a[(u inside {[3:200],8'd255})];
assign e11=a[((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)];
always_ff @(posedge clk) if((u inside {[3:200],8'd255})) y12<=a; else y12<=b;
always_ff @(posedge clk) if(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e12<=a; else e12<=b;
assign y13=(u inside {[3:200],8'd255})+b;
assign e13=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)+b;
assign y14=(u inside {[3:200],8'd255})==en;
assign e14=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)==en;
always_comb begin automatic int k=0; while((u inside {[3:200],8'd255})&&k<3) k++; y15=k; end
always_comb begin automatic int k=0; while(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)&&k<3) k++; e15=k; end
always_comb begin y16=0; for(int k=0;k<3&&(u inside {[3:200],8'd255});k++) y16=y16+1; end
always_comb begin e16=0; for(int k=0;k<3&&((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);k++) e16=e16+1; end
always_comb if(en) y17=1; else if((u inside {[3:200],8'd255})) y17=2; else y17=3;
always_comb if(en) e17=1; else if(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e17=2; else e17=3;
assign y18=|(u inside {[3:200],8'd255});
assign e18=|((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
assign y19=8'((u inside {[3:200],8'd255}));
assign e19=8'(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255));
assign y20=(u inside {[3:200],8'd255}) inside {1};
assign e20=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255) inside {1};
assign y21=a>>(u inside {[3:200],8'd255});
assign e21=a>>((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255);
always_latch if((u inside {[3:200],8'd255})) y22=b;
always_latch if(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e22=b;
wire wy23=(u inside {[3:200],8'd255}); always_ff @(posedge wy23) y23<=b;
wire we23=((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255); always_ff @(posedge we23) e23<=b;
always_ff @(posedge clk iff (u inside {[3:200],8'd255})) y24<=b;
always_ff @(posedge clk iff ((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e24<=b;
task automatic Ty25 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Ty25 ((u inside {[3:200],8'd255}),y25);
task automatic Te25 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Te25 (((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255),e25);
function automatic logic [7:0] Gy26 (input logic q); return q?9:4; endfunction assign y26=Gy26 ((u inside {[3:200],8'd255}));
function automatic logic [7:0] Ge26 (input logic q); return q?9:4; endfunction assign e26=Ge26 (((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255));
function automatic logic Ry27 (input logic [15:0] a,b); return (u inside {[3:200],8'd255}); endfunction assign y27=Ry27 (a,b);
function automatic logic Re27 (input logic [15:0] a,b); return ((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255); endfunction assign e27=Re27 (a,b);
always_comb begin y28=0; repeat((u inside {[3:200],8'd255})) y28=y28+1; end
always_comb begin e28=0; repeat(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e28=e28+1; end
struct packed {logic [2:0] g; logic h;} vy29; assign vy29='{g:2,h:(u inside {[3:200],8'd255})}; assign y29=vy29;
struct packed {logic [2:0] g; logic h;} ve29; assign ve29='{g:2,h:((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)}; assign e29=ve29;
always_comb unique if((u inside {[3:200],8'd255})) y30=1; else y30=0;
always_comb unique if(((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)) e30=1; else e30=0;
assign y31=en?a:(u inside {[3:200],8'd255})?b:7;
assign e31=en?a:((b[7:0]>=3&&b[7:0]<=200)||b[7:0]==255)?b:7;
endmodule
