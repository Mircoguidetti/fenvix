//C e05 clk=2
// embedding / LUT: N lanes each reading a dual port ROM filled by an initial with a function; piecewise linear, tables as localparam 2-D
module e05 #(parameter N = 128)(input clk, input [N-1:0][15:0] x, input [1:0] f, output logic signed [N-1:0][15:0] y);
  localparam int S = 64; typedef logic signed [15:0] t2 [4][S];
  function automatic t2 mk(); for (int g = 0; g < 4; g++) for (int i = 0; i < S; i++) begin automatic int v = (i - S/2) * 512; case (g) 0: mk[g][i] = 16'(v / 2); 1: mk[g][i] = v < 0 ? 16'(v / 8) : 16'(v); 2: mk[g][i] = 16'((v * v) >>> 16); default: mk[g][i] = 16'(32767 - (v * v) / 32768); endcase end endfunction
  localparam t2 T = mk(); logic signed [15:0] ram [S]; initial for (int i = 0; i < S; i++) ram[i] = 16'(i * i * 7 - 300);
  for (genvar l = 0; l < N; l++) begin : g
    logic [5:0] i; logic signed [15:0] a, b, r; logic [9:0] fr; logic signed [26:0] m; assign i = x[l][15:10] ^ 6'h20;
    always_ff @(posedge clk) begin a <= T[f][i]; b <= i == S-1 ? T[f][i] : T[f][i+1]; fr <= x[l][9:0]; r <= ram[x[l][5:0]]; m <= (b - a) * signed'({1'b0, fr}); y[l] <= 16'(a + (m >>> 10)) ^ r; end
  end
endmodule
