module c #(parameter W=4)(input logic clk, input logic [W-1:0] d); logic [W-1:0] st; always_ff @(posedge clk) st <= st + d; endmodule
module t(input logic clk, input logic [7:0] d, output logic [7:0] y); c #(.W(8)) a(.clk, .d); assign y = a.st ^ 8'hf; endmodule
