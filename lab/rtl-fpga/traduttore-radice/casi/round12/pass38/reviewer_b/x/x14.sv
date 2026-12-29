
module x14(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [63:0] acc; always_ff @(posedge clk) if (rst) acc <= 0; else acc <= acc + {56'b0, a} * b; assign {r, q} = {acc[63:32], acc[7:0]};
endmodule
