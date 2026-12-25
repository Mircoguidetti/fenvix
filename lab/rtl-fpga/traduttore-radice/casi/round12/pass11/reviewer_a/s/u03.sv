module u03(input clk, input [3:0] a, b, input [1:0] m, output logic [3:0] y, output logic [6:0] seg, output logic [15:0] bcd);
 class cfg; localparam int N = 3; endclass
 always_comb unique0 if (m == 0) y = a & b; else if (m == 1) y = a | b; else y = a ^ 4'(cfg::N);
 always_comb case (a) inside 4'h0: seg = 7'h3f; 4'h1: seg = 7'h06; 4'h2, 4'h3: seg = 7'h5b; [4:7]: seg = 7'h66; default: seg = '1; endcase
 function automatic void dig(input [13:0] v, output logic [15:0] d); d = 0; for (int i = 13; i >= 0; i--) begin for (int k = 0; k < 4; k++) if (d[k*4 +: 4] >= 5) d[k*4 +: 4] += 3; d = {d[14:0], v[i]}; end endfunction
 always_ff @(posedge clk) dig({a, b, m, a}, bcd);
endmodule
