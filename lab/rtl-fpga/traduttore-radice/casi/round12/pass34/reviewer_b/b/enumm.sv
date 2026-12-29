module t(input logic clk, rst, input logic up, dn, output logic [2:0] s, output logic l, f, output logic [31:0] nm);
 typedef enum logic [2:0] {A=1, B=3, C=4, D=6} e; e x; always_ff @(posedge clk) if (rst) x <= x.first; else if (up) x <= x.next(); else if (dn) x <= x.prev(2);
 assign s = x, l = x == x.last, f = x inside {A, [C:D]}; assign nm = x.num();
endmodule
