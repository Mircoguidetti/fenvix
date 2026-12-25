module oa8(input clk, rst, input start, input [15:0] n, d, output reg [15:0] q, r, output reg done);
 reg [4:0] c; reg [16:0] p; reg [15:0] dd; reg [16:0] s; reg busy; always @(posedge clk) if (rst) begin busy <= 0; done <= 0; c <= 0; end else begin done <= 0; if (start && !busy) begin busy <= 1; c <= 16; p <= 0; q <= n; dd <= d; end else if (busy) begin s = {p[15:0], q[15]} - {1'b0, dd}; if (s[16]) begin p <= {p[15:0], q[15]}; q <= {q[14:0], 1'b0}; end else begin p <= s; q <= {q[14:0], 1'b1}; end c <= c - 1; if (c == 1) begin busy <= 0; done <= 1; end end end always @* r = p[15:0];
endmodule
