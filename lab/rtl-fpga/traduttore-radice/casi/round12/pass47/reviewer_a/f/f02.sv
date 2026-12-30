module t(input clk, input [7:0] d, input [2:0] s, input we, output logic [7:0] q, output logic [3:0] n);
// queue with $countones, function with a static loop variable, and a compound assignment
logic [7:0] m [8]; logic [7:0] v;
function automatic int first(input logic [7:0] x); for (int i = 0; i < 8; i++) if (!x[i]) return i; return -1; endfunction
int k; assign k = first(v);
always_ff @(posedge clk) begin if (we && k >= 0) begin m[k] <= d; v[k] <= 1'b1; end if (v[s]) begin q <= m[s]; v[s] <= 1'b0; end end
assign n = $countones(v);
endmodule
