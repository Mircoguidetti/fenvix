module ja2(input clk, input [2:0] i,j, input we, input [15:0] d, output logic [63:0] y, z, w);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = 64'(~32'($onehot(d))); assign z = 64'(32'(^m[i]) - 32'(&m[j])); assign w = 64'(-32'($countones(m[i]))) + 64'(~32'(m[i] >> 4)); 
endmodule
