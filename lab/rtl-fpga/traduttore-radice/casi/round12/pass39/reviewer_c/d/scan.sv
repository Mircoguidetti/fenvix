// scan chain through instance array and generate, clock mux by test mode, reset synchroniser, icg cell instance
module icg(input clk, en, te, output gck); logic q; always_latch if (!clk) q<=en|te; assign gck=clk&q; endmodule
module sdff #(parameter W=8)(input ck, rn, se, si, input [W-1:0] d, output logic [W-1:0] q, output so); always_ff @(posedge ck or negedge rn) if (!rn) q<='0; else q<= se?{q[W-2:0],si}:d; assign so=q[W-1]; endmodule
module scan #(parameter N=6)(input clk, input arst_n, input se, si, te, input [N-1:0] en, input [N-1:0][7:0] d, output [N-1:0][7:0] q, output so);
 logic [1:0] rs; always_ff @(posedge clk or negedge arst_n) if (!arst_n) rs<=0; else rs<={rs[0],1'b1}; wire rn = te ? arst_n : rs[1];
 wire [N:0] ch; assign ch[0]=si; assign so=ch[N];
 for (genvar i=0;i<N;i++) begin : b wire g; icg c(clk,en[i],se,g); sdff #(8) f(g,rn,se,ch[i],d[i]^(i?q[i-1]:8'h0),q[i],ch[i+1]); end
endmodule
