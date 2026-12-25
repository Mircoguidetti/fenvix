module os_string_bits(input clk, input [7:0] a, output logic [23:0] y); localparam [23:0] K = "xy"; assign y = K ^ a; endmodule
