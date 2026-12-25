module s0(input clk, input [6:0] i, input [15:0] d, output logic [255:0] q, output [15:0] y);
 logic [7:0] k; assign k = 8'd240 - {1'b0,i};
 always_ff @(posedge clk) q[k -: 16] <= d;
 assign y = q[(9'd200 - i) +: 16];
endmodule
