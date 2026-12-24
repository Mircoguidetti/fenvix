module C2c(input clk, input skip, last, sel, input [7:0] a, d, output [7:0] t0, t1);
  reg [7:0] t [0:1];
  always @(posedge clk) begin : all
    begin : one
      if (skip) begin t[1] <= 8'h0; disable one; end
      t[sel] <= d;
      if (last) begin t[0] <= a; disable all; end
    end
    t[1][0] <= 1'b1;
  end
  assign t0 = t[0]; assign t1 = t[1];
endmodule
