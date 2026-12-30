`default_nettype none
module b01s(input wire clk, input wire [7:0] d); logic [7:0] st; always_ff @(posedge clk) st <= st + d; endmodule
module b01(input wire clk, input wire [7:0] d, output wire [7:0] dbg); b01s u(.clk, .d); assign dbg = u.st ^ 8'h1; endmodule
