module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] sh [4];
 always_ff @(posedge clk) begin logic [7:0] r; r = a; /*verilator unroll_disable*/ for (int i=0;i<5;i++) begin r = r + sh[1]; sh[1] <= r; end sh[0] <= a; sh[2] <= sh[0]; sh[3] <= sh[2]; y <= r+sh[3]; end
endmodule
