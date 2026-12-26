// en1 enum next wrap
module t(input clk, input [7:0] a, output logic [7:0] g, h); typedef enum logic [2:0] {A=1,B=3,C=6} e; e x, y; always_ff @(posedge clk) begin if (a[0]) x <= A; else x <= x.next(); if (a[0]) y <= A; else y <= y == A ? B : y == B ? C : y == C ? A : e'(0); end
assign g = {x.num() == 3, x.last() == C, x.first() == A, 2'b0, x}; assign h = {3'b111, 2'b0, y}; endmodule
