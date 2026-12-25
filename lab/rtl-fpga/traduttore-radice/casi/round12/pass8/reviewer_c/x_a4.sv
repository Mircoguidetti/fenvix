module t(input clk, input [7:0] d, input [1:0] k, output logic [7:0] y, output logic [31:0] o);
 // wire read in a loop index and a latch made from it
 logic [31:0] v; wire [7:0] w = v[8*k +: 8]; logic [7:0] l; always_latch if (clk) l = v[7:0]; always @(posedge clk) begin for (int i=0;i<3;i++) begin v[8*i +: 8] = v[8*i +: 8] + d; y <= w ^ l; end end assign o = v; endmodule
