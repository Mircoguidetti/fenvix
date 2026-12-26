module t(input clk, input [7:0] x, output reg [7:0] q, p);
  // thermometer: ones up to the first bit that is set
  task fill(input [7:0] x, output [7:0] y);
    integer i;
    begin : loop
      for (i = 0; i < 8; i = i + 1) begin
        y[i] = 1'b1;
        if (x[i]) disable loop;
      end
    end
  endtask
  initial begin q = 0; p = 0; end
  always @(posedge clk) fill(x, q);
  reg stop; integer k;     // the same: the bits after the first one stay as they are
  always @(posedge clk) begin stop = 0; for (k = 0; k < 8; k = k + 1) begin if (!stop) p[k] <= 1'b1; if (x[k]) stop = 1; end end
endmodule
