module pdiv(input clk, input [15:0] x, w, input [3:0] sel, output logic [15:0] y [8]);
  // eight channels, each with its delay lines and its ratio
  logic [15:0] a [8][128], b [8][128];
  always_ff @(posedge clk) for (int c = 0; c < 8; c++) begin
    a[c][0] <= x ^ 16'(c); b[c][0] <= w + 16'(c);
    for (int i = 1; i < 128; i++) begin a[x][i] <= a[c][i-1]; b[c][i] <= b[c][i-1]; end
    y[c] <= a[c][127] / b[c][127];
  end
endmodule
