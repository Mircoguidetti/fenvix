module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg r1=0,r2=0; always @(posedge clk or negedge c) if (!c) {r2,r1}<=0; else {r2,r1}<={r1,1'b1}; always @(posedge clk or negedge r2) if (!r2) g<=0; else g<=g+1; always @* h={r2,r1};
endmodule
