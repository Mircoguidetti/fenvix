module t05(input clk, input [2:0] op, input signed [31:0] a, b, output logic signed [31:0] y, output logic [31:0] h, output logic z, n, c, v);
 logic [32:0] s; logic signed [63:0] p; logic signed [32:0] ma, mb;
 always_comb begin ma = {op[0] & a[31], a}; mb = {op[1] & b[31], b}; p = ma * mb; h = p[63:32]; s = {1'b0, a} + {1'b0, op[2] ? ~b : b} + op[2];
  unique case (op) 0: y = a / b; 1: y = a % b; 2: y = $unsigned(a) / $unsigned(b); 3: y = a >>> b[4:0]; 4: y = {31'd0, a < b}; 5: y = {31'd0, $unsigned(a) < $unsigned(b)}; 6: y = s[31:0]; default: y = p[31:0]; endcase
  z = y == 0; n = y[31]; c = s[32]; v = (a[31] == b[31] ^ op[2]) && (s[31] != a[31]); end
endmodule
