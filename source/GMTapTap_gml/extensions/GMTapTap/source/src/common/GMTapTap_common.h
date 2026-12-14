// GMTapTap: helpers shared by the desktop code (src/native) and the iOS implementation (src/ios).
// Include it after the generated header (it uses gm::wire from code_gen/core).
#pragma once

#include <cstdint>
#include <deque>
#include <mutex>
#include <optional>
#include <string>
#include <utility>

#include "core/GMExtWire.h"

#define GMTAPTAP_VERSION "1.0.0"

namespace gmtt
{
    // TapTapStatus values, as plain ints for the payload structs
    constexpr std::int32_t kOk = 0;
    constexpr std::int32_t kNotInitialized = -1;
    constexpr std::int32_t kNotSupported = -2;
    constexpr std::int32_t kInvalidArgument = -3;
    constexpr std::int32_t kAlreadyInitialized = -4;
    constexpr std::int32_t kNoActivity = -5;
    constexpr std::int32_t kBusy = -6;
    constexpr std::int32_t kNotLoggedIn = -7;
    constexpr std::int32_t kCancelled = -8;
    constexpr std::int32_t kRestartRequired = -9;
    constexpr std::int32_t kPlatformNotFound = -10;
    constexpr std::int32_t kSdkError = -100;

    // TapTapListener values
    constexpr int kListenerCount = 7;
    constexpr size_t kMaxPending = 32;

    // The text taptap_get_last_error returns. Written by every call that fails (cleared by the ones that succeed)
    inline std::mutex& last_error_mutex()
    {
        static std::mutex m;
        return m;
    }

    inline std::string& last_error_storage()
    {
        static std::string s;
        return s;
    }

    inline void set_last_error(std::string text)
    {
        std::lock_guard<std::mutex> lock(last_error_mutex());
        last_error_storage() = std::move(text);
    }

    inline std::string last_error()
    {
        std::lock_guard<std::mutex> lock(last_error_mutex());
        return last_error_storage();
    }

    // The four fields every one-shot callback result starts with
    inline gm::wire::StructStream make_result(std::int32_t status, const std::string& message, double error_code = 0)
    {
        gm::wire::StructStream s;
        s.add("success", status == kOk);
        s.add("status", status);
        s.add("error_code", error_code);
        s.add("error_message", message);
        return s;
    }

    inline gm::wire::StructStream ok_result()
    {
        set_last_error(std::string());
        return make_result(kOk, std::string());
    }

    // Records the error and returns a failure result for it
    inline gm::wire::StructStream fail_result(std::int32_t status, const std::string& message, double error_code = 0)
    {
        set_last_error(message);
        return make_result(status, message, error_code);
    }

    // A listener slot: the GML function, or the payloads that came before it was set (oldest dropped past 32)
    struct ListenerSlot
    {
        gm::wire::GMFunction fn;
        std::deque<gm::wire::StructStream> pending;
    };

    class Listeners
    {
    public:
        void set(int which, const gm::wire::GMFunction& fn)
        {
            std::deque<gm::wire::StructStream> flush;
            {
                std::lock_guard<std::mutex> lock(m_);
                if (which < 0 || which >= kListenerCount)
                    return;
                slots_[which].fn = fn;
                flush.swap(slots_[which].pending);
            }
            for (auto& p : flush)
                fn.call(p);
        }

        void remove(int which)
        {
            std::lock_guard<std::mutex> lock(m_);
            if (which < 0 || which >= kListenerCount)
                return;
            slots_[which].fn = nullptr;
            slots_[which].pending.clear();
        }

        void clear()
        {
            std::lock_guard<std::mutex> lock(m_);
            for (auto& s : slots_) {
                s.fn = nullptr;
                s.pending.clear();
            }
        }

        void deliver(int which, const gm::wire::StructStream& payload)
        {
            gm::wire::GMFunction fn;
            {
                std::lock_guard<std::mutex> lock(m_);
                if (which < 0 || which >= kListenerCount)
                    return;
                if (!slots_[which].fn) {
                    auto& q = slots_[which].pending;
                    if (q.size() >= kMaxPending)
                        q.pop_front();
                    q.push_back(payload);
                    return;
                }
                fn = slots_[which].fn;
            }
            fn.call(payload);
        }

    private:
        std::mutex m_;
        ListenerSlot slots_[kListenerCount];
    };
}
