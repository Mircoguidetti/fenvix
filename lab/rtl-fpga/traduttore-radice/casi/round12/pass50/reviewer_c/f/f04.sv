// two tiles with a bidirectional ring: arrays of ports with structs, slots, ejection, parity protected, module arrays with index in the parameters through defparam-less generate, wires by concatenation of arrays
module f04 #(parameter int N = 6, PW = 64) (input logic clk, rst_n, input logic [N-1:0] iv, input logic [N-1:0][2:0] idst, input logic [N-1:0][PW-1:0] ip, output logic [N-1:0] ir, ov, output logic [N-1:0][PW-1:0] op, output logic [N-1:0] perr);
  typedef struct packed { logic v; logic [2:0] d; logic par; logic [PW-1:0] p; } s_t; s_t [1:0][N-1:0] rg; s_t [1:0][N-1:0] ri;
  always_comb begin ri[0] = {rg[0][N-2:0], rg[0][N-1]}; ri[1] = {rg[1][0], rg[1][N-1:1]}; end
  for (genvar i = 0; i < N; i++) begin : n
    wire [2:0] fw = idst[i] >= i ? idst[i] - 3'(i) : 3'(idst[i] + N - i); wire dir = fw > N / 2; wire ej0 = ri[0][i].v && ri[0][i].d == i, ej1 = ri[1][i].v && ri[1][i].d == i && !ej0; wire ok = idst[i] < N && idst[i] != i;
    assign ir[i] = ok && !(ri[dir][i].v && !(dir ? ej1 : ej0));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rg[0][i] <= '0; rg[1][i] <= '0; ov[i] <= 0; op[i] <= '0; perr[i] <= 0; end else begin
      rg[0][i] <= ej0 ? '0 : ri[0][i]; rg[1][i] <= ej1 ? '0 : ri[1][i]; if (iv[i] && ir[i]) rg[dir][i] <= '{v: 1'b1, d: idst[i], par: ^{idst[i], ip[i]}, p: ip[i]};
      ov[i] <= ej0 | ej1; op[i] <= ej0 ? ri[0][i].p : ri[1][i].p; perr[i] <= ej0 ? ^{ri[0][i].d, ri[0][i].par, ri[0][i].p} : ej1 & ^{ri[1][i].d, ri[1][i].par, ri[1][i].p}; end end
endmodule
