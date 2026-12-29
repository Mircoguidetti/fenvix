interface bus #(parameter W=4); logic [W-1:0] w = W'(5); wire [W-1:0] c = W'(9); endinterface
module t(input clk, output logic [7:0] y); bus #(6) b(); logic [7:0] r = b.w + b.c; always_ff @(posedge clk) begin r <= r + b.w; y <= r; b.w <= b.w + 1; end endmodule
