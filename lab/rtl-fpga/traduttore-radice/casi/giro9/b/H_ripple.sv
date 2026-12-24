module ripple(input clk, input rst_n, output [11:0] q);
  genvar i;
  wire [12:0] c; assign c[0] = clk;
  generate for (i=0;i<12;i=i+1) begin: g
    reg t; always @(negedge c[i] or negedge rst_n) if (!rst_n) t <= 0; else t <= ~t;
    assign c[i+1] = t; assign q[i] = t;
  end endgenerate
endmodule
