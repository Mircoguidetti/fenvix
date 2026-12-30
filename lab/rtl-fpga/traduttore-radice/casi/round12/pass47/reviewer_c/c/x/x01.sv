module x01 #(parameter int N = 64, parameter string MODE = "EXP") (input logic clk, input logic [7:0][5:0] a, output logic [7:0][15:0] y, output logic [15:0] g);
  typedef logic [15:0] t_t [N]; function automatic t_t mk(); real x; for (int i = 0; i < N; i++) begin x = -4.0 * i / N; mk[i] = MODE == "EXP" ? 16'($rtoi($exp(x) * 32768.0 + 0.5)) : 16'($rtoi(32768.0 / (1.0 + $exp(-x)))); end endfunction
  localparam t_t T = mk(); localparam int G = $rtoi($sqrt(2.0) * 4096.0); localparam real PI = 3.14159265; localparam logic signed [15:0] S = 16'($rtoi($sin(PI / 6.0) * 16384.0));
  always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) y[i] <= T[a[i]]; g <= 16'(G) ^ S; end
endmodule
