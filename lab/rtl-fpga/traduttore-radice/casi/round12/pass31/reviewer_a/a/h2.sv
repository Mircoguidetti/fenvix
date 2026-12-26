// uart + baud with real-ish params
module t #(parameter CLK_HZ = 1_000_000, parameter BAUD = 115200, localparam DIV = CLK_HZ / BAUD)(input clk, rst, input rx, input [7:0] td, input ts, output reg tx, output reg [7:0] rd, output reg rv, output tb);
  reg [$clog2(DIV):0] tc, rc; reg [3:0] ti, ri; reg [9:0] sh; reg [1:0] sy; reg [7:0] rs;
  assign tb = ti != 0;
  always @(posedge clk) if (rst) begin tx <= 1; ti <= 0; tc <= 0; end else if (ti == 0) begin tx <= 1; if (ts) begin sh <= {1'b1, td, 1'b0}; ti <= 10; tc <= DIV - 1; end end
    else begin tx <= sh[0]; if (tc == 0) begin tc <= DIV - 1; sh <= sh >> 1; ti <= ti - 1; end else tc <= tc - 1; end
  always @(posedge clk) begin sy <= {sy[0], rx}; rv <= 0; if (rst) begin ri <= 0; rc <= 0; rd <= 0; end else if (ri == 0) begin if (!sy[1]) begin ri <= 1; rc <= DIV / 2; end end
    else if (rc == 0) begin rc <= DIV - 1; ri <= ri + 1; if (ri == 1 && sy[1]) ri <= 0; else if (ri >= 2 && ri <= 9) rs[ri - 2] <= sy[1]; else if (ri == 10) begin ri <= 0; if (sy[1]) begin rd <= rs; rv <= 1; end end end else rc <= rc - 1; end
endmodule
