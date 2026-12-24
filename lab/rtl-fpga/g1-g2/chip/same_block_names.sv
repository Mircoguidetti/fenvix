// round 33 (HIGH and MEDIUM, six reviewers): the branches of a generate if with the same block name (sel), or without a
// name (then both are genblk1), with other instances inside: the copy of the instance tree was left out, and a bench bind
// into sbn_half or sbn_full made no monitor
module sbn_half(input logic clk, input logic [7:0] a, output logic [7:0] y);
  initial y = 8'd0;
  always @(posedge clk) y <= a;
endmodule
module sbn_full #(parameter STEP = 1) (input logic clk, input logic [7:0] a, output logic [7:0] y);
  initial y = 8'd0;
  if (STEP > 2) begin : tail
    sbn_half h(.clk(clk), .a(a), .y());
  end else begin : tail
    sbn_half h [STEP:1] (.clk(clk), .a(a), .y());
  end
  always @(posedge clk) y <= a + STEP;
endmodule
module sbn(input logic clk, input logic [7:0] d, output logic [7:0] q);
  wire [7:0] t [0:2];
  wire [7:0] s [0:2];
  for (genvar i = 0; i < 3; i = i + 1) begin : st
    if (i == 0) begin : sel
      sbn_half u(.clk(clk), .a(d), .y(t[0]));
    end else begin : sel
      sbn_full #(.STEP(i + 1)) u(.clk(clk), .a(t[i - 1]), .y(t[i]));
    end
    if (i == 1) sbn_full #(.STEP(4)) v(.clk(clk), .a(d), .y(s[i]));
    else sbn_half v(.clk(clk), .a(d), .y(s[i]));
  end
  initial q = 8'd0;
  always @(posedge clk) q <= t[2] + s[1];
endmodule
