interface f8_bus; wire [7:0] #7 data; modport src(output data); modport dst(input data); endinterface
module f8_src(input wire [7:0] d, f8_bus.src b); assign b.data = d + 8'd1; endmodule
module f8_dst(input wire clk, f8_bus.dst b, output reg [7:0] q); initial q=0; always @(posedge clk) q<=b.data; endmodule
module f8(input wire clk, input wire [7:0] d, output wire [7:0] q);
f8_bus b(); f8_src s(.d(d),.b(b)); f8_dst t(.clk(clk),.b(b),.q(q)); endmodule
