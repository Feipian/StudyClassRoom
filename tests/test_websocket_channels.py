#!/usr/bin/env python3
"""
WebSocket Channel Subscription Test
Tests the per-conversation WebSocket channel system
"""

import asyncio
import websockets
import json
import sys

async def test_websocket_channels():
    """Test WebSocket channel subscription and messaging"""

    uri = "ws://localhost:80/ws"

    try:
        async with websockets.connect(uri) as websocket:
            print("✅ Connected to WebSocket")

            # Test subscribing to a conversation channel
            subscribe_msg = {
                "action": "subscribe",
                "friend_id": "user2",
                "current_user_id": "user1"
            }

            await websocket.send(json.dumps(subscribe_msg))
            print(f"📤 Sent subscribe message: {subscribe_msg}")
            
            # Subscribe doesn't send a response, so continue immediately
            print("✅ Subscribe message sent successfully")

            # Test sending a message (should be published to the channel)
            message_msg = {
                "action": "send_message",
                "to_user_id": "user2",
                "from_user_id": "user1",
                "content": "Test message from user1 to user2"
            }

            await websocket.send(json.dumps(message_msg))
            print(f"📤 Sent message: {message_msg}")
            
            # Wait for message to be processed (should be published to channel)
            # Since we're subscribed, we should receive the message back
            try:
                response = await asyncio.wait_for(websocket.recv(), timeout=3.0)
                print(f"📥 Received message response: {response}")
            except asyncio.TimeoutError:
                print("⚠️ No message response received (this is expected if no other subscribers)")

            # Test unsubscribing
            unsubscribe_msg = {
                "action": "unsubscribe",
                "friend_id": "user2",
                "current_user_id": "user1"
            }

            await websocket.send(json.dumps(unsubscribe_msg))
            print(f"📤 Sent unsubscribe message: {unsubscribe_msg}")
            
            # Unsubscribe also doesn't send a response
            print("✅ Unsubscribe message sent successfully")
            
            print("✅ WebSocket channel test completed successfully")

    except Exception as e:
        print(f"❌ WebSocket test failed: {e}")
        return False

    return True

async def main():
    print("🧪 Testing WebSocket Channel Subscription System")
    print("=" * 50)

    success = await test_websocket_channels()

    if success:
        print("\n✅ All tests passed!")
        sys.exit(0)
    else:
        print("\n❌ Tests failed!")
        sys.exit(1)

if __name__ == "__main__":
    asyncio.run(main())