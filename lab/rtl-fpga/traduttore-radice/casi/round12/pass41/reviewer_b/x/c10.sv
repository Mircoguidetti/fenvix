module c10(input logic clk, input logic w, input logic [2:0] a, r, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [8]; logic wl; logic [2:0] al; logic [7:0] dl; always_latch if (!clk) begin wl = w; al = a; dl = d; end always_latch if (clk & wl) m[al] = dl; assign q = m[r];
endmodule
