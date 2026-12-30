module q1(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y); // tasks with an index
 logic [7:0] m [6]; task automatic wr(input int k, input [7:0] v); m[k] <= v; endtask
 always_ff @(posedge clk) begin for (int i = 0; i < 5; i++) if (d[i]) wr(i, d); if (d[7]) wr(s, ~d); end assign y = m[s[1:0]]; endmodule
module q2(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y);
 logic [7:0] m [6]; task automatic wr(input int k, input [7:0] v); m[k] <= v; endtask
 always_ff @(posedge clk) begin for (int i = 0; i < 6; i++) if (d[i]) wr(i + 1, d); end assign y = m[s[1:0]]; endmodule
module q3(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y);
 logic [7:0] m [6]; task automatic wr(input int k, input [7:0] v); m[k] <= v; endtask
 always_ff @(posedge clk) begin for (int i = 0; i < 6; i++) if (d[i]) wr(i, d); end assign y = m[s[1:0]]; endmodule
module q4(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y); // static task: the input keeps its value
 logic [7:0] m [6]; int g; task wr(input int k, input [7:0] v); g = k; m[g] <= v; endtask
 always_ff @(posedge clk) begin for (int i = 0; i < 6; i++) if (d[i]) wr(i + 1, d); end assign y = m[s[1:0]]; endmodule
module q5(input [2:0] s, input [31:0] d, output logic [7:0] y); // the function is called from another module too
 function automatic [7:0] f(input [31:0] v, input signed [3:0] k); f = v[k*4 +: 8]; endfunction assign y = f(d, s) ^ f(d, 1); endmodule
module q6(input [2:0] s, input [31:0] d, output logic [7:0] y);
 function automatic [7:0] f(input [31:0] v, input signed [2:0] k); f = v[k*4 +: 8]; endfunction assign y = f(d, 3'(s & 3)) ^ f(d, 5); endmodule
module q7(input clk, input [2:0] s, input [31:0] d, output logic [7:0] y); // ring: k-1 with k = 0
 function automatic [7:0] f(input [31:0] v, input int k); f = v[(k-1)*8 +: 8]; endfunction always_ff @(posedge clk) begin y <= 0; for (int i = 0; i < 4; i++) if (s == i) y <= f(d, i); end endmodule
module q8(input clk, input [2:0] s, input [7:0] d, output logic [7:0] y);
 logic [5:0][7:0] m; function automatic logic [7:0] rd(input logic [2:0] k); rd = m[k]; endfunction
 always_ff @(posedge clk) begin m[s] <= d; end always_comb begin y = 0; for (int i = 0; i < 6; i++) y ^= rd(3'(i)); y ^= rd(s); end endmodule
