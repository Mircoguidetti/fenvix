module t(input clk, input [7:0] a, output logic [7:0] y,e,y1,e1);
typedef enum logic [1:0] {S0,S1,S2} st; st s,n; always_ff @(posedge clk) s<=n; always_comb begin n=s; unique case (s) S0: if (a[0]) n=S1; S1: n=a[1]?S2:S0; S2: n=st'(a[3:2]); default: n=S0; endcase end assign y=s; assign e=y;
always_ff @(posedge clk) y1<= s.next(); always_ff @(posedge clk) case(s) 0: e1<=1; 1:e1<=2; 2: e1<=0; default: e1<=0; endcase
endmodule
