module st3(input clk, input we, input [16:0] a, input [31:0] d, output logic [31:0] q);
 logic [31:0] ram [0:(1<<17)-1];
 integer i;
 initial begin for (i=0;i<(1<<17);i=i+1) ram[i] = 32'h0; end
 always @(posedge clk) begin if (we) ram[a] <= d; q <= ram[a]; end
endmodule
