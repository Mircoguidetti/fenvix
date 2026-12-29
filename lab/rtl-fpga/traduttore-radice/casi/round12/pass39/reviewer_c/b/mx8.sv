// generated clock from an element of same array?  divider chain in packed vec: wire bit is not clock
module mx8(input clk, input a, output [4:0] o, output logic [3:0] n);
 logic [4:0] c; assign c[4] = a ^ c[1];
 always_ff @(posedge clk) c[0] <= ~c[0];
 always_ff @(posedge clk) if (c[0]) c[3:1] <= c[3:1] + c[4];
 logic en; always_ff @(posedge clk) en <= c[4]; wire k = clk & en;
 always_ff @(negedge clk) n <= n + c[4:1];
 assign o=c;
endmodule
