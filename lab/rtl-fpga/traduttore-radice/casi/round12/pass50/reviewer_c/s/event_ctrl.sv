
module event_ctrl (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always @(posedge clk, negedge rst_n) begin if (!rst_n) y = 0; else y = y + d; end
endmodule
