module ja1(input clk, input [2:0] i,j, input we, input [15:0] d, output logic [63:0] y, z, w);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = 64'(~32'(m[i][15:12])); assign z = 64'(32'(m[i][15:12]) - 32'(m[j][15:8])); assign w = 64'(32'(m[i][7:0]) - 32'(m[j][3])); 
endmodule
