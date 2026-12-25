// top=t clocks=clk=2
module dff(input c, rn, sn, d, output logic q); always_ff @(posedge c or negedge rn or negedge sn) if (!rn) q<=0; else if (!sn) q<=1; else q<=d; endmodule
module t(input clk, rst_n, input [3:0] s, input [3:0] d, output [3:0] q, output logic [3:0] g, output logic [2:0] j, output tick); for (genvar i=0;i<4;i++) dff u(clk,rst_n&~(s[i]&d[i]),~s[i],d[i],q[i]);
 // Johnson counter self-correcting, one-shot with async clear by its own output
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) j<=0; else j<={j[1:0],~j[2]}; logic p, pc; always_ff @(posedge clk or posedge pc) if (pc) p<=0; else p<=s[0]; always_ff @(negedge clk) pc<=p; assign tick=p;
 always_ff @(posedge clk) begin g<=q; if (j==3'b010||j==3'b101) g<='0; end endmodule
