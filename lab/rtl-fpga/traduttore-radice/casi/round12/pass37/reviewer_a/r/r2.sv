module bank(input logic clk, input logic ce,we, input logic [3:0] be, input logic [4:0] a, input logic [31:0] d, output logic [31:0] q); /*verilator no_inline_module*/
 logic [31:0] m[32]; always_ff @(posedge clk) if (ce) begin if (we) begin for (int i=0;i<4;i++) if (be[i]) m[a][8*i+:8]<=d[8*i+:8]; end else q<=m[a]; end endmodule
module r2(input logic clk, input logic ce,we, input logic [3:0] be, input logic [6:0] a, input logic [31:0] d, output logic [31:0] q); logic [1:0] s; logic [31:0] qq[4]; always_ff @(posedge clk) if (ce) s<=a[6:5];
 for (genvar i=0;i<4;i++) bank b(.clk,.ce(ce&&a[6:5]==i),.we,.be,.a(a[4:0]),.d,.q(qq[i])); assign q=qq[s]; endmodule
