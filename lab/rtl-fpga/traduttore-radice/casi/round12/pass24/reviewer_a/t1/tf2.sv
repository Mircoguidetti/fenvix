module tf2(input clk, input [7:0] a, output logic [7:0] q);
function automatic logic [7:0] gmul(input logic [7:0] x, y); logic [7:0] p, m, k; p = 0; m = x; k = y; for (int i = 0; i < 8; i++) begin if (k[i]) p = p ^ m; m = {m[6:0], 1'b0} ^ (m[7] ? 8'h1b : 8'h00); end return p; endfunction
function automatic logic [7:0] inv(input logic [7:0] x); logic [7:0] r; r = 0; for (int i = 1; i < 256; i++) if (gmul(x, 8'(i)) == 8'd1) r = 8'(i); return r; endfunction
function automatic logic [255:0][7:0] tab(); for (int i = 0; i < 256; i++) begin logic [7:0] b; b = inv(8'(i)); tab[i] = b ^ {b[6:0], b[7]} ^ {b[5:0], b[7:6]} ^ {b[4:0], b[7:5]} ^ {b[3:0], b[7:4]} ^ 8'h63; end endfunction
localparam logic [255:0][7:0] S = tab(); always_ff @(posedge clk) q <= S[a]; endmodule
