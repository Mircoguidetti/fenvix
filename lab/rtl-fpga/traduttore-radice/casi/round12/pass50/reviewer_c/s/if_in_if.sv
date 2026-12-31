interface ia; logic [15:0] q; endinterface interface ib; ia x (); logic r; endinterface module mi (ib p, input logic [15:0] d); assign p.x.q = d; assign p.r = ^d; endmodule
module if_in_if (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ib u (); mi m (u, d); assign y = u.x.q ^ {15'b0, u.r};
endmodule
