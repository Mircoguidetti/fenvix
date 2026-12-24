//C clk=2
module a_struct(input clk, input rst_n, input [31:0] i, output [31:0] o, output [7:0] f);
 typedef struct packed { logic [3:0] op; logic signed [11:0] imm; union packed { logic [15:0] raw; struct packed { logic [7:0] hi, lo; } b; } u; } t;
 t r[2]; t x; assign x = i;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) r <= '{default:'0}; else begin r[0] <= x; r[1] <= r[0]; r[1].imm <= r[0].imm >>> x.op; r[1].u.b.hi <= r[0].u.b.lo + 1; end
 assign o = r[1]; assign f = r[0].u.b.hi;
endmodule
