<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Http\Requests\UpdateProfileRequest;
use App\Models\AuditLog;
use App\Services\AccountService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules\Password;

class ProfileController extends Controller
{
    public function edit(Request $request)
    {
        $user = $request->user()->load('profile');

        return view('profile', ['user' => $user]);
    }

    public function update(UpdateProfileRequest $request): RedirectResponse
    {
        $user = $request->user();
        $user->update(['name' => $request->validated('name')]);
        if (! $user->isAdmin()) {
            $user->profile()->updateOrCreate([], $request->safe()->only(['phone', 'farm_name', 'location', 'farm_size_ha', 'main_crops']));
        }

        return back()->with('status', 'Profile saved.');
    }

    public function password(Request $request): RedirectResponse
    {
        $data = $request->validateWithBag('password', [
            'current_password' => ['required', 'string'],
            'password' => ['required', 'confirmed', Password::min(10)->letters()->numbers()],
        ]);
        $user = $request->user();
        if (! Hash::check($data['current_password'], $user->password)) {
            return back()->withErrors(['current_password' => 'The current password is incorrect.'], 'password');
        }
        $user->update(['password' => $data['password']]);
        $user->tokens()->delete();
        // Invalidate this user's other browser sessions and refresh the stored hash for this one.
        Auth::logoutOtherDevices($data['password']);
        AuditLog::record($user->id, 'user.password_changed', 'user', $user->id);

        return back()->with('status', 'Password updated.');
    }

    public function destroy(Request $request, AccountService $accounts): RedirectResponse
    {
        $user = $request->user();
        if ($user->isAdmin()) {
            return back()->with('error', 'Administrators cannot delete their own account. Ask another administrator to manage your account.');
        }

        $data = $request->validateWithBag('delete', [
            'password' => ['required', 'string'],
        ]);
        if (! Hash::check($data['password'], $user->password)) {
            return back()->withErrors(['password' => 'The password is incorrect.'], 'delete');
        }

        $accounts->delete($user); // photos are removed from every replica before any row is dropped
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('home')->with('status', 'Your account and all stored photos have been deleted.');
    }
}
