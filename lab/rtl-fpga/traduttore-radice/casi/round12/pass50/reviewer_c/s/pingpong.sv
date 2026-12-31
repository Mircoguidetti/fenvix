
module pingpong (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [2][512]; logic s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else if (d == 0) s <= ~s; always_ff @(posedge clk) begin if (v) m[s][{a, b, d[2:0]}] <= e; y <= m[~s][{b, a, d[5:3]}]; end
endmodule
