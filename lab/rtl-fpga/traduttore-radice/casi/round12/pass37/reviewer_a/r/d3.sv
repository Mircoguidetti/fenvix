module d3(input logic clk, input logic we, input logic [3:0] wa,ra, input logic [7:0] d, output logic [7:0] q);
 // memoria a latch con porte di clock
 logic [7:0] m[16]; logic [15:0] g; logic [7:0] dl; logic wl; logic [3:0] al; always_latch if (!clk) begin wl=we; al=wa; end always_ff @(posedge clk) dl<=d;
 for (genvar i=0;i<16;i++) begin assign g[i]=clk&wl&(al==i); always_latch if (g[i]) m[i]=dl; end assign q=m[ra];
endmodule
