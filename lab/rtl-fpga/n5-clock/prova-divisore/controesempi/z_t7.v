module q(input clk, input rst, output [3:0] o0, output [3:0] o1);
  reg [3:0] t,
`ifdef LARGO
            p;
`else
            p2;
`endif
  always @(posedge clk or posedge rst) if (rst) t <= 4'd3; else t <= t;
  always @(posedge clk) p2 <= p2 + 4'd1;
  assign o0 = t; assign o1 = p2;
endmodule
