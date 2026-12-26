// v2 class static fn with casez const
class C #(int W = 8); static function int lead(logic [3:0] x); casez (x) 4'b1???: return 0; 4'b01??: return 1; default: return 4; endcase endfunction endclass
module t(input [7:0] a, output [7:0] g, h); localparam int L = C#(8)::lead(4'b0101); assign g = a + L; assign h = a + 1; endmodule
