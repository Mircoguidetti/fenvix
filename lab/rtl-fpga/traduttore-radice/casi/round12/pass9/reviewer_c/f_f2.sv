module f2(input clk, we, input [2:0] wa, i, j, input [7:0] d, input [4:0] s, output logic [31:0] y, output logic [31:0] z, output logic lt, output logic [31:0] w);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[wa] <= d;
 assign y = ~m[i] >> s;
 assign z = (m[i] - m[j]) >> s;
 assign lt = 32'(m[i]) - 32'(m[j]) < 32'(m[wa]) ;
 assign w = (32'(m[i]) ^ ~32'(m[j])) >> 3;
endmodule
