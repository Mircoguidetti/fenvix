
module wait_order (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] p; always_ff @(posedge clk) begin p = d + e; y <= p; end
endmodule
