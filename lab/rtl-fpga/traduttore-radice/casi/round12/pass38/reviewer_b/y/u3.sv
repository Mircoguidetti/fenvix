
module u3(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rs; always_ff @(posedge clk) rs <= rst; logic rt; always_ff @(posedge clk or posedge rs) if (rs) rt <= 1; else rt <= 0; always_ff @(posedge clk or posedge rt) if (rt) begin q <= 0; r <= 0; end else begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r + q : r; end
endmodule
