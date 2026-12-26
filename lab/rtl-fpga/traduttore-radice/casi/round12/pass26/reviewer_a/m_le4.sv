let st = 3;
module le4(input clk, input [7:0] a, output logic [7:0] q, output [7:0] y); typedef struct packed {logic [3:0] st; logic [3:0] b;} s_t; s_t s; enum logic [1:0] {A, B = 2} st; always_ff @(posedge clk) begin s.st <= a[3:0]; s.b <= '{default: 1}; st <= st == A ? B : A; end assign y = {s.st, 4'(st)}; assign q = s; localparam s_t C = '{st: 5, b: 6}; wire [7:0] unused = C.st; endmodule
