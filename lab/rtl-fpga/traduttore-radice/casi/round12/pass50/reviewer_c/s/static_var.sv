
module static_var (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_ff @(posedge clk) begin static logic [15:0] acc = 0; acc = acc + d; y <= acc; end
endmodule
