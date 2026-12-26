module xbar(input clk, input [31:0][31:0] d, input [31:0][4:0] s, output logic [31:0][31:0] q); always_ff @(posedge clk) for(int i=0;i<32;i++) q[s[i]]<=d[i]; endmodule
