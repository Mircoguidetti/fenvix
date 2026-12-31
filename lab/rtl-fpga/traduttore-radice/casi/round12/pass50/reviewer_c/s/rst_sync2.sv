
module rst_sync2 (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[0], 1'b1}; wire rn = s[1]; always_ff @(posedge clk or negedge rn) if (!rn) y <= 0; else y <= y + d;
endmodule
