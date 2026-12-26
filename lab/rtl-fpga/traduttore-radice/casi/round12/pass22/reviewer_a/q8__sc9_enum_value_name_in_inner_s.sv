// sc9 enum value name in inner scope later
module t(input [7:0] a, output logic [7:0] g, h); localparam IDLE = 5; if (1) begin : b assign g = IDLE + a; typedef enum logic [1:0] {IDLE = 2} e; e q; assign q = IDLE; end assign h = a + 5; endmodule
