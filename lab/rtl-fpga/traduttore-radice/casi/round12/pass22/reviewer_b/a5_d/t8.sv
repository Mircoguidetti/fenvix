module t(input clk, input [7:0] a, output logic [7:0] y,e,y1,e1);
logic [7:0] m [16]; always_ff @(posedge clk) begin m[a[3:0]]<=a; if (a[7]) m[a[3:0]][3:0]<=4'hf; y<=m[a[7:4]]; end
logic [7:0] k [16]; wire [7:0] w= a[7]?{a[7:4],4'hf}:a; always_ff @(posedge clk) begin k[a[3:0]]<=w; e<=k[a[7:4]]; end
assign y1=m[a[3:0]^4'd5]; assign e1=k[a[3:0]^4'd5];
endmodule
