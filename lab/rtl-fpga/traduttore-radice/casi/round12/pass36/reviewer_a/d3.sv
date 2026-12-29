module d3(input logic wclk, rclk, rst_n, input logic [7:0] d, output logic [7:0] q, output logic [7:0] w);
 always_ff @(posedge rclk or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) w <= 0; else w <= w ^ d; endmodule
