module n3a(input logic clk, input logic [14:0] r, output logic [3:0] y); always_ff @(posedge clk) begin int k; k=0; while (k<14 && !r[13-k]) k++; y<=4'(k); end endmodule
module n3b(input logic clk, input logic [14:0] r, output logic [3:0] y); function automatic logic [3:0] f(input logic [14:0] r); int k; k=0; while (k<14 && !r[13-k]) k++; return 4'(k); endfunction always_ff @(posedge clk) y<=f(r); endmodule
module n3c(input logic clk, input logic [15:0] r, output logic [4:0] y); always_comb begin y=0; while (y<16 && !r[15-y]) y++; end endmodule
module n3d(input logic clk, input logic [15:0] r, output logic [4:0] y); always_comb begin y=0; for (int i=0;i<16 && !r[i];i++) y++; end endmodule
module n3e(input logic clk, input logic [7:0] r, input logic [3:0] i, output logic y,z); assign y = i<8 && r[i]; assign z = i<8 ? r[i] : 1'b0; endmodule
module n3f(input logic clk, input logic [70:0] r, input logic [6:0] i, output logic y,z); assign y = i<71 && r[i]; assign z = i<71 ? r[i] : 1'b0; endmodule
