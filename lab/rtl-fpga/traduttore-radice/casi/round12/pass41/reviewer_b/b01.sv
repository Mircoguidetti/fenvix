module b01(input logic clk, input logic [7:0] a, b, c, input logic [1:0] p, output logic [7:0] o);
 logic [7:0] t [4]; logic [7:0] r [4];
 task automatic tk(inout logic [7:0] t [4]); if (c[4]) begin t[2] = a; if (c[5]) return; end t[p] = b; endtask
 always_comb begin for (int i=0;i<4;i++) t[i] = r[i]; tk(t); t[1] = t[p] + 8'd1; end
 always_ff @(posedge clk) for (int i=0;i<4;i++) r[i] <= t[i]; assign o = r[p];
endmodule
