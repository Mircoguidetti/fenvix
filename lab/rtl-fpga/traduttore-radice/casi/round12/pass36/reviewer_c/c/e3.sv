// conv line buffer + window with unpacked 2D shift, generate adder tree recursive module, param type
module addtree #(parameter int N = 9, W = 16, localparam int OW = W + $clog2(N))(input logic clk, input logic signed [W-1:0] x [N], output logic signed [OW-1:0] y);
  if (N == 1) begin : g1 assign y = OW'(x[0]); end
  else begin : gn
    localparam int NL = N/2, NR = N - NL; logic signed [W + $clog2(NL) - 1:0] a; logic signed [W + $clog2(NR) - 1:0] b;
    addtree #(NL, W) l(.clk, .x(x[0:NL-1]), .y(a)); addtree #(NR, W) r(.clk, .x(x[NL:N-1]), .y(b));
    if (N > 4) begin : r1 always_ff @(posedge clk) y <= a + b; end else begin : c assign y = a + b; end
  end
endmodule
module e3 #(parameter int WIDTH = 12, K = 3, C = 2)(input logic clk, rst_n, input logic v, input logic [C-1:0][7:0] px, input logic signed [7:0] k [C][K][K], input logic [4:0] zp, output logic signed [23:0] y [C], output logic ov, output logic eol);
  logic [$clog2(WIDTH)-1:0] col; logic [15:0] row; logic [C-1:0][7:0] lb [K-1][WIDTH]; logic [C-1:0][7:0] win [K][K]; logic [3:0] vq;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin col <= '0; row <= '0; vq <= '0; end else begin
    vq <= {vq[2:0], v && row >= K-1 && col >= K-1};
    if (v) begin if (col == WIDTH-1) begin col <= '0; row <= row + 1; end else col <= col + 1; end end
  always_ff @(posedge clk) if (v) begin
    lb[0][col] <= px; for (int i = 1; i < K-1; i++) lb[i][col] <= lb[i-1][col];
    for (int r = 0; r < K; r++) begin win[r][0] <= r == 0 ? px : lb[r-1][col]; for (int c = 1; c < K; c++) win[r][c] <= win[r][c-1]; end end
  for (genvar c = 0; c < C; c++) begin : gc
    logic signed [16:0] pr [K*K]; logic signed [16+$clog2(K*K):0] s;
    for (genvar r = 0; r < K; r++) for (genvar q = 0; q < K; q++) always_ff @(posedge clk) pr[r*K+q] <= ($signed({1'b0, win[r][q][c]}) - $signed({4'b0, zp})) * k[c][K-1-r][K-1-q];
    addtree #(.N(K*K), .W(17)) t(.clk, .x(pr), .y(s)); always_ff @(posedge clk) y[c] <= 24'(s) <<< zp[0];
  end
  assign ov = vq[3]; assign eol = v && col == WIDTH-1;
endmodule
