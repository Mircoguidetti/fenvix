module sum(input clk, rst, input v, last, input [15:0] d, output logic [7:0] good, bad);
  logic [15:0] acc; wire [16:0] s = acc + d; wire [15:0] n = s[15:0] + s[16];
  always_ff @(posedge clk) if (rst) begin acc <= 0; good <= 0; bad <= 0; end else if (v) begin acc <= last ? 16'd0 : n; if (last) begin if (n == 16'hffff) good <= good + 8'd1; else bad <= bad + 8'd1; end end
endmodule
