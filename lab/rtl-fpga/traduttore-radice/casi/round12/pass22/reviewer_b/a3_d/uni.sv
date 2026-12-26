module t(input clk, input [31:0] a, input [2:0] s, output logic [7:0] y,e,y1,e1,y2,e2,y3,e3);
typedef enum logic [1:0] {A,B,C,D} e_t; e_t st; assign st=e_t'(a[1:0]);
localparam logic [1:0] K [2] = '{1,2};
always_comb begin y=0; unique if (st==A) y=1; else if (st inside {A,B}) y=2; else y=3; end
always_comb begin e=0; if (st==A) e=1; else if (st inside {A,B}) e=2; else e=3; end
always_comb begin y1=0; unique if (a[3:0]==K[0]) y1=1; else if (a[3:0]==K[1]) y1=2; else y1=3; end
always_comb begin e1=0; if (a[3:0]==K[0]) e1=1; else if (a[3:0]==K[1]) e1=2; else e1=3; end
always_comb begin y2=0; unique if (a[3:0]!=1) y2=1; else if (a[3:0]==1) y2=2; else y2=3; end
always_comb begin e2=0; if (a[3:0]!=1) e2=1; else if (a[3:0]==1) e2=2; else e2=3; end
always_comb begin y3=0; unique if (a[3:0] ==? 4'b1??0) y3=1; else if (a[3:0]==4'b1000) y3=2; else y3=3; end
always_comb begin e3=0; if (a[3:0] ==? 4'b1??0) e3=1; else if (a[3:0]==4'b1000) e3=2; else e3=3; end
endmodule
