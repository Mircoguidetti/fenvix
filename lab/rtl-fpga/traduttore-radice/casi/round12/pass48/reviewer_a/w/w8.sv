module t(input logic clk, rst, input logic [7:0] a, output logic [7:0] y);
logic [7:0] signals, bool, delete_, new_, vlSelf, self, this_, NULL_, unsigned_; always_ff @(posedge clk) begin signals <= a; vlSelf <= signals; end assign bool = vlSelf; assign y = bool;
endmodule
