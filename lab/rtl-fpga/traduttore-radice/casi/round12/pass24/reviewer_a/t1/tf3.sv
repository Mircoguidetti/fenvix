module tf3(input clk, input [7:0] a, output logic [7:0] q);
function automatic logic [255:0][7:0] tab(); logic [7:0] x; x = 1; tab = 0; for (int i = 0; i < 256; i++) begin tab[i] = x; x = {x[6:0], 1'b0} ^ (x[7] ? 8'h1d : 0); end endfunction
function automatic logic [255:0][7:0] lg(); logic [255:0][7:0] t; t = tab(); lg = 0; for (int i = 0; i < 255; i++) for (int j = 0; j < 256; j++) if (t[i] == 8'(j)) lg[j] = 8'(i); endfunction
localparam logic [255:0][7:0] S = tab(), L = lg(); always_ff @(posedge clk) q <= S[8'(L[a] + 8'd3)]; endmodule
