module shiftdet(input clk, rst, input b, v, output logic lock, output logic [5:0] n, output logic [3:0] err);
  logic [47:0] s; wire [47:0] nx = {s[46:0], b}; wire [47:0] diff = nx ^ 48'hF62846284628; logic [5:0] pop;
  always_comb begin pop = 0; for (int i = 0; i < 48; i++) pop += diff[i]; end
  always_ff @(posedge clk) if (rst) begin s <= 0; lock <= 0; n <= 0; err <= 0; end else if (v) begin s <= nx;
    if (pop <= 3) begin lock <= 1; n <= 0; err <= pop[3:0]; end else if (lock) begin n <= n + 1; if (n == 47) lock <= 0; end end
endmodule
