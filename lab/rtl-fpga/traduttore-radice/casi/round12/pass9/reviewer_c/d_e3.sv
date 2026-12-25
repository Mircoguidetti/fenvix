module e3(input clk, rst_n, input [7:0] a, input [2:0] i, input we, output logic [7:0] y, output logic [7:0] z, output logic [15:0] c);
 logic [7:0] m [8]; logic [7:0] shadow [8]; 
 always_comb begin shadow = m; shadow[i] = a; if (we) shadow[a[2:0]][7:4] = a[3:0]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default: 8'h5a}; else m <= shadow;
 assign y = shadow[~i]; assign z = m.sum() with (item & 8'h0f);
 always_ff @(posedge clk) c <= {c[7:0], m[i] ^ shadow[0]};
endmodule
