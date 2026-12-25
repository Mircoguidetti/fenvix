module f1(input clk, we, input [2:0] wa, i, j, input [7:0] d, input [4:0] s, output logic [31:0] y, output logic [31:0] z, output logic lt);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[wa] <= d;
 assign y = m[i] >> s;
 assign z = {24'd0, m[j]} >> s[2:0];
 assign lt = 32'(m[i]) + 32'(m[j]) < 32'(m[wa]) ;
endmodule
