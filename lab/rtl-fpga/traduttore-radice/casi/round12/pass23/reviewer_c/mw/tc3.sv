module tc3(input clk, en, input [15:0] a, b, output logic [63:0] y0, output logic [63:0] e0, output logic [63:0] y1, output logic [63:0] e1, output logic [63:0] y2, output logic [63:0] e2, output logic [63:0] y3, output logic [63:0] e3, output logic [63:0] y4, output logic [63:0] e4, output logic [63:0] y5, output logic [63:0] e5, output logic [63:0] y6, output logic [63:0] e6, output logic [63:0] y7, output logic [63:0] e7, output logic [63:0] y8, output logic [63:0] e8, output logic [63:0] y9, output logic [63:0] e9, output logic [63:0] y10, output logic [63:0] e10, output logic [63:0] y11, output logic [63:0] e11, output logic [63:0] y12, output logic [63:0] e12, output logic [63:0] y13, output logic [63:0] e13, output logic [63:0] y14, output logic [63:0] e14, output logic [63:0] y15, output logic [63:0] e15, output logic [63:0] y16, output logic [63:0] e16, output logic [63:0] y17, output logic [63:0] e17, output logic [63:0] y18, output logic [63:0] e18, output logic [63:0] y19, output logic [63:0] e19, output logic [63:0] y20, output logic [63:0] e20, output logic [63:0] y21, output logic [63:0] e21, output logic [63:0] y22, output logic [63:0] e22, output logic [63:0] y23, output logic [63:0] e23, output logic [63:0] y24, output logic [63:0] e24);
logic signed [7:0] s; assign s=a[7:0]; logic [7:0] u; assign u=b[7:0]; logic signed [3:0] t; assign t=b[3:0]; logic [3:0][3:0] p; assign p=a; logic [3:0] m[4]; assign m='{a[15:12],a[11:8],a[7:4],a[3:0]}; typedef enum logic [2:0] {A0=1,B0=3,C0=6} en_t; en_t n; assign n=en_t'(a[2:0]);
assign y0=(s>t&&t>-3);
assign e0=(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
always_comb if((s>t&&t>-3)) y1=1; else y1=0;
always_comb if((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))) e1=1; else e1=0;
assign y2=(s>t&&t>-3)?5:6;
assign e2=(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))?5:6;
assign y3=!(s>t&&t>-3);
assign e3=!(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
assign y4=en&&(s>t&&t>-3);
assign e4=en&&(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
assign y5=(s>t&&t>-3)||en;
assign e5=(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))||en;
assign y6=en&(s>t&&t>-3);
assign e6=en&(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
assign y7={(s>t&&t>-3)};
assign e7={(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))};
assign y8={3{(s>t&&t>-3)}};
assign e8={3{(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))}};
always_comb case((s>t&&t>-3)) 1'b1:y9=7; default:y9=8; endcase
always_comb case((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))) 1'b1:e9=7; default:e9=8; endcase
always_comb case(1'b1) (s>t&&t>-3):y10=7; default:y10=8; endcase
always_comb case(1'b1) (($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3)):e10=7; default:e10=8; endcase
assign y11=a[(s>t&&t>-3)];
assign e11=a[(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))];
always_ff @(posedge clk) if((s>t&&t>-3)) y12<=a; else y12<=b;
always_ff @(posedge clk) if((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))) e12<=a; else e12<=b;
assign y13=(s>t&&t>-3)+b;
assign e13=(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))+b;
assign y14=(s>t&&t>-3)==en;
assign e14=(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))==en;
always_comb begin automatic int k=0; while((s>t&&t>-3)&&k<3) k++; y15=k; end
always_comb begin automatic int k=0; while((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))&&k<3) k++; e15=k; end
always_comb begin y16=0; for(int k=0;k<3&&(s>t&&t>-3);k++) y16=y16+1; end
always_comb begin e16=0; for(int k=0;k<3&&(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));k++) e16=e16+1; end
always_comb if(en) y17=1; else if((s>t&&t>-3)) y17=2; else y17=3;
always_comb if(en) e17=1; else if((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))) e17=2; else e17=3;
assign y18=|(s>t&&t>-3);
assign e18=|(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
assign y19=8'((s>t&&t>-3));
assign e19=8'((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3)));
assign y20=a>>(s>t&&t>-3);
assign e20=a>>(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3));
task automatic Ty21 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Ty21 ((s>t&&t>-3),y21);
task automatic Te21 (input logic q,output logic [63:0] r); r=q?9:4; endtask always_comb Te21 ((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3)),e21);
struct packed {logic [2:0] g; logic h;} vy22; assign vy22='{g:2,h:(s>t&&t>-3)}; assign y22=vy22;
struct packed {logic [2:0] g; logic h;} ve22; assign ve22='{g:2,h:(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))}; assign e22=ve22;
always_comb unique if((s>t&&t>-3)) y23=1; else y23=0;
always_comb unique if((($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))) e23=1; else e23=0;
assign y24=en?a:(s>t&&t>-3)?b:7;
assign e24=en?a:(($signed(a[7:0])>$signed({{4{b[3]}},b[3:0]}))&&($signed(b[3:0])>-3))?b:7;
endmodule
