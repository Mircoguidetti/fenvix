module x8(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= a[7:0]; else q <= d; assign o = q;
endmodule
