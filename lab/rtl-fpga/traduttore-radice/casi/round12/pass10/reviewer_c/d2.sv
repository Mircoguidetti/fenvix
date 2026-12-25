module d2(input clk, input [3:0] row, input [2:0] col, input [7:0] d, input we, output logic [7:0] q, output [255:0] m);
 logic [255:0] mem;
 always_ff @(posedge clk) begin if (we) mem[(32 - row*2 - col[0])*8 - 1 -: 8] <= d; q <= mem[255 - row*16 - col*2 -: 8]; end
 assign m = mem;
endmodule
