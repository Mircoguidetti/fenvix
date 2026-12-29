// weight-stationary systolic array in one module, mixed borders, skewed inputs
module sys1 #(parameter R=4, C=4, W=8, A=24)(input logic clk, input logic rst_n, input logic load, input logic en,
  input logic signed [W-1:0] a_in [R], input logic signed [W-1:0] w_in [C], input logic signed [A-1:0] bias [C], output logic signed [A-1:0] y [C], output logic vld);
  logic signed [W-1:0] h [0:R-1][0:C];
  logic signed [W-1:0] w [0:R][0:C-1];
  logic signed [A-1:0] v [0:R][0:C-1];
  logic [R+C-1:0] vp;
  always_comb begin
    for (int r=0;r<R;r++) h[r][0] = a_in[r];
    for (int c=0;c<C;c++) begin w[0][c] = w_in[c]; v[0][c] = bias[c]; end
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      for (int r=0;r<R;r++) for (int c=0;c<C;c++) begin h[r][c+1] <= '0; w[r+1][c] <= '0; v[r+1][c] <= '0; end
    end else begin
      for (int r=0;r<R;r++) for (int c=0;c<C;c++) begin
        if (load) w[r+1][c] <= w[r][c];
        if (en) begin h[r][c+1] <= h[r][c]; v[r+1][c] <= v[r][c] + h[r][c]*w[r+1][c]; end
      end
    end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vp <= '0; else if (en) vp <= {vp[R+C-2:0], 1'b1};
  assign vld = vp[R+C-1];
  always_comb for (int c=0;c<C;c++) y[c] = v[R][c];
endmodule
